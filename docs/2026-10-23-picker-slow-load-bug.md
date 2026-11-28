# 打开图片选择器要几十秒？—— MatisseSwift 相册加载性能 Bug 记录

> 日期：2026-10-23
> 影响范围：`MatisseSwift` iOS 端选择器（`MediaLoader` / `MimeType` / `MediaItem`）
> 现象：Demo 运行后点击"加载图片"（Pick media），需要很长时间才能看到相册网格内容；照片库越大越慢，呈明显线性甚至倍数放大。
> 实测结论：2686 项资产的库上，从打开到网格可渲染 ≈ 54 秒；修复后 ≈ 0.3 秒。

---

## 一、现象

Demo App 点进选择器后，界面长时间停留在空白页，数秒到数十秒后网格才一次性出现。模拟器上小相册库不明显，真机上几千张照片的库会慢到让人以为卡死了。

关键线索是：**慢的不是缩略图加载，而是网格出现之前的那段空白**。缩略图部分用的是 `LazyVGrid` + `PHCachingImageManager` + `.opportunistic`，按需加载本身没有问题。也就是说瓶颈在"枚举资产 → 构建 `MediaItem` 列表"这个阶段。

## 二、排查：从点击到渲染，代码到底做了什么

打开选择器后 `MatissePicker` 通过 `.task { loadAlbums() }` 触发加载，完整链路是：

```
loadAlbums()
 └─ loadAlbumsSync()                    ← 后台串行执行
     ├─ "All Media"：PHAsset.fetchAssets 全库取出，逐个 shouldInclude()
     ├─ process(smartAlbums)：每个智能相册再取全量资产，逐个 shouldInclude()
     ├─ process(userAlbums)：每个用户相册再取全量资产，逐个 shouldInclude()
     └─ 回主线程设置 selectedAlbum
          └─ .onChange(selectedAlbum) 触发 reloadAssets()
               └─ loadAssetsSync()      ← 又一次全库枚举
                    └─ 每个 asset 构造 MediaItem，MediaItem.init 里再次解析 mime
```

而每个 `shouldInclude()` 和 `MediaItem.init` 都会走到同一个函数：

```swift
// 修复前 MimeType.swift
public static func from(asset: PHAsset) -> MimeType? {
    let resources = PHAssetResource.assetResources(for: asset)  // ← 罪魁祸首
    if let first = resources.first {
        let ext = (first.originalFilename as NSString).pathExtension.lowercased()
        return MimeType.fromExtension(ext)
    }
    ...
}
```

## 三、根因：`PHAssetResource.assetResources(for:)` 被当成了免费接口

`PHAssetResource.assetResources(for:)` 不是读内存属性——它是一次**同步的、到照片库守护进程（photolibraryd）的 XPC 往返**，单次耗时通常在毫秒级，且随库状态波动。它适合"选中某一张后按需解析"，完全不适合在列表阶段对每个资产调用。

而旧实现恰恰把它放在了三个全量循环里。以 N 张照片、K 个包含该照片的相册估算：

| 阶段 | `assetResources` 调用次数 |
|---|---|
| "All Media" 全量枚举（只为取 count 和封面） | N |
| 每个智能相册逐资产 `shouldInclude`（只为求 `hasAny`，且不提前退出） | ≈ N × 智能相册数（Recents 几乎包含全部） |
| 每个用户相册逐资产 `shouldInclude` | ≈ N × 用户相册数 |
| `onChange(selectedAlbum)` 后 `loadAssetsSync` 重建列表 | 2N（`shouldInclude` 一次 + `MediaItem.init` 再一次） |

5000 张照片、十来个相册的库，就是**十万次量级**的同步守护进程调用，全部串行跑完才回主线程渲染——这就是"很长时间才能加载出所有内容"的直接原因。

还有一个值得反思的对照：**Android 原版 Matisse 没有这个问题**，因为它用 MediaStore 的 SQL 查询（`MEDIA_TYPE IN (...)`）在数据库层面一次性过滤，逐行读的只是查询结果。Swift 移植时想当然地把"按 MIME 过滤"翻译成了"逐资产解析文件名后缀"，把 O(1) 次查询变成了 O(相册数 × N) 次进程间通信——这是移植类项目最容易踩的坑：**接口形状相似，成本模型完全不同**。

## 四、修复方案

思路：**把过滤下推到 fetch 层（和 Android 版对齐），让逐资产解析只发生在真正需要的地方**。三个文件、各改一处。

### 1. 过滤下推：`PHFetchOptions.predicate`

```swift
// MediaLoader.swift（修复后）
private static func makeAssetsOptions(allowedMimeTypes: Set<MimeType> = .ofAll()) -> PHFetchOptions {
    let options = PHFetchOptions()
    options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
    options.predicate = makeMediaTypePredicate(for: allowedMimeTypes)
    return options
}

private static func makeMediaTypePredicate(for allowedMimeTypes: Set<MimeType>) -> NSPredicate {
    var mediaTypes = Set<PHAssetMediaType>()
    for mime in allowedMimeTypes {
        switch mime.kind {
        case .video:      mediaTypes.insert(.video)
        case .image, .gif: mediaTypes.insert(.image)
        }
    }
    if mediaTypes.isEmpty {
        return NSPredicate(value: false)
    }
    return NSPredicate(format: "mediaType IN %@", mediaTypes.map { $0.rawValue })
}
```

`mediaType` 是 Photos 框架文档明确支持谓词的字段，过滤在守护进程侧完成，返回的结果天然只含允许的类型。于是：

- "All Media" 的 count/cover 直接用 `result.count` / `result.firstObject`，**零枚举**；
- 相册是否有内容退化为 `assets.count > 0`（不满足的相册——如纯图配置下的"视频"相册——自动被跳过）；
- `shouldInclude()` 整个函数删除。

### 2. 热路径降级为廉价近似分类

列表阶段只需要"图片 vs 视频"这个粒度，而 `asset.mediaType` 是 fetch 结果自带的物化属性，读它没有额外成本：

```swift
// MimeType.swift（新增）
public static func approximate(for mediaType: PHAssetMediaType) -> MimeType? {
    switch mediaType {
    case .image: return .jpeg   // 近似值，后续精化
    case .video: return .mp4
    default:     return nil
    }
}
```

`MediaItem.init` 改用它。`MimeType.from(asset:)`（精确版本，仍走 `PHAssetResource`）保留原样，供真正需要精确类型的场景一次性调用。

### 3. 精确类型（GIF 角标）懒精化

唯一必须精确到文件类型的，是"这张图是不是 GIF"（网格 GIF 角标 + `GifSizeFilter`）。方案是**每个可见 cell 只精化一次**：

```swift
// MediaItem.swift（新增）
private var mimeRefined = false

public func refineMimeTypeIfNeeded() {
    guard !mimeRefined, let asset else { return }
    mimeRefined = true
    guard let refined = MimeType.from(asset: asset), refined != mimeType else { return }
    mimeType = refined
}
```

由 `MediaGridCell.onAppear` 触发（`mimeType` 相应从 `let` 改为 `@Published var`，角标在精化后自动刷新）。一屏可见 cell 不过几十个，几十次 `assetResources` 调用完全可以忽略。

这里有个正确性论证：`GifSizeFilter` 等过滤器只在用户**点击 cell** 时（`SelectionState.toggle`）执行，而能被点击的 cell 必然已经可见——所以"可见才精化"不会让过滤器拿到过期的近似类型。

### 修复后的成本模型

| 阶段 | 修复前 | 修复后 |
|---|---|---|
| 相册列表 | ≈ (相册数 + 1) × N 次守护进程往返 | 0 次（仅几次 fetch 查询） |
| 网格列表构建 | 2N 次 | 0 次（只读物化属性） |
| GIF 精确识别 | N 次 | 可见 cell 数（≈ 数十次） |

## 五、日志实测：修复前 54 秒 → 修复后 0.2 秒

光有成本模型推算还不够，我们给加载链路加了计时日志直接做了 A/B 实测（这也是本文最有说服力的部分）。

**测量方法**：

1. `MediaLoader.loadAlbums` / `loadAssets` 的 async 入口处打 `[MatissePerf]` 日志，输出耗时、条目数和精确 mime 解析的累计次数（`MimeType.resourceLookups` 计数器）；
2. Demo 增加 `--auto-open-picker` 启动参数，`onAppear` 时自动打开选择器，绕开"无头模拟器无法点击 UI"的问题；
3. `simctl addmedia` 向模拟器相册灌入约 1000 张测试图（连同系统自带内容共 2686 项资产）；
4. 用 `git checkout d6a0f67 -- <旧版四个文件>` 切回修复前实现，加同样的日志分别编译测量，再恢复。

**实测结果**（iOS 模拟器，2686 项资产，6 个相册）：

| 指标 | 修复前 | 修复后 |
|---|---|---|
| `loadAlbums` | **37,347 ms** | 246 ms |
| `loadAssets` | **16,791 ms** | 77 ms |
| 精确 mime 解析（守护进程往返） | 13,547 次 | **0 次** |
| 从打开到网格可渲染 | ≈ 54 秒 | ≈ 0.3 秒 |

两个数字精确印证了根因分析：

- 修复前 `loadAssets` 的解析次数增量 = 13,547 − 8,175 = **5,372 = 2 × 2686**——每个资产在 `shouldInclude` 和 `MediaItem.init` 各解析一次，分毫不差；
- 修复前单次解析平均 ≈ 3~4.6ms，与"`PHAssetResource.assetResources(for:)` 是一次同步 XPC 往返、毫秒级成本"的判断一致。13.5k 次 × 毫秒级 = 用户看到的"很长时间"。

值得一提的是：真实设备上照片库往往是模拟器的几倍到几十倍，且相册更多，修复前的耗时只会更糟——这正是 Demo 里"点加载图片要等很久"的完整解释。

## 六、踩坑记录：`PHAsset` 并没有 `uniformTypeIdentifier`

第一版修复我走了一条弯路：设想直接读 `asset.uniformTypeIdentifier`（以为它是 fetch 自带的物化属性）来替代文件名后缀解析。结果编译直接报错：

```
error: value of type 'PHAsset' has no member 'uniformTypeIdentifier'
```

这个属性**在 `PHAssetResource` 上，不在 `PHAsset` 上**——要拿它就必须先做一次 `assetResources(for:)` 调用，等于绕回原点。这也解释了为什么最终方案是"`mediaType` 近似 + 可见 cell 懒精化"，而不是"一个便宜的唯一类型标识"。`PHAsset` 上真正零成本可用的类型信息，只有 `mediaType` 和 `mediaSubtypes`（而 GIF 恰好不是一种 subtype）。

## 七、验证

1. **日志 A/B 实测**（见第五节）：同一台模拟器、同一份相册数据，新旧实现各跑一遍，54 秒 → 0.3 秒，mime 解析 13,547 次 → 0 次。
2. **编译**：`xcodebuild -project Demo/MatisseDemo.xcodeproj -sdk iphonesimulator build` 通过。
3. **运行**：安装到已启动的模拟器，授予相册权限、`simctl addmedia` 灌入测试图片后启动，App 正常渲染。
4. **谓词逻辑**：用独立 Swift 脚本对 `NSPredicate(format: "mediaType IN %@")` 做了 7 组评估（图片/视频/混合/空集合），全部符合预期——特别是空 MIME 集合返回 `NSPredicate(value: false)`，保证不会错误地全量放行。

测量用的 `[MatissePerf]` 日志和 `--auto-open-picker` 启动参数保留在了代码里，后续回归可以随时复测：

```bash
xcrun simctl launch --console-pty <device> com.zhihu.matisse.MatisseDemo --auto-open-picker
# [MatissePerf] loadAlbums: 246 ms, albums: 6, exact mime lookups so far: 0
# [MatissePerf] loadAssets: 77 ms, items: 2686, exact mime lookups so far: 0
```

## 八、经验总结

1. **Photos 框架的接口成本天差地别**：`PHAsset.fetchAssets` / 物化属性（`mediaType`、`duration`、`pixelWidth`…）是廉价的；`PHAssetResource.assetResources(for:)` 是每次一个 XPC 往返的"重"接口，只适合按需、小批量调用。
2. **过滤逻辑要下推到 fetch 层**：能用 `PHFetchOptions.predicate` 表达的条件，绝不要在 Swift 循环里逐对象判断。这也正是 Android 版用 SQL `WHERE` 做的事情。
3. **移植项目要重新核对成本模型**：两边 API"能做同样的事"不代表"花同样的代价"。移植时逐个对照原实现的查询/遍历次数，是比对照 API 名字更重要的事。
4. **"只在需要时精确"**：列表阶段用粗粒度分类驱动 UI，精确类型延迟到 cell 可见时补充——把重操作的数量从 O(库大小) 压到 O(屏幕大小)。
