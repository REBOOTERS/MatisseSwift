# 选完图片后结果网格错乱？—— scaledToFill 溢出布局 Bug 记录

> 日期：2026-11-28
> 影响范围：Demo App 的选中结果网格（`MatisseDemoApp.swift`）；同模式写法在任何 SwiftUI 网格里都会翻车
> 现象：在选择器中选完 9 张图，回到 Demo 页面后结果网格完全错乱——图片互相重叠、溢出到相邻单元格、顶出屏幕边距，且每张图宽度不一。

---

## 一、现象

选择器内部一切正常（网格整齐、圆角统一），但点击完成后，Demo 首页展示选中结果的位置变成了"叠画现场"：横版照片横向撑爆自己的格子、压到旁边的图，整行内容超出屏幕左右边距。

对比一个关键细节：**同一批 `MediaItem` 在选择器网格里显示是正常的**。这说明问题不在数据（缩略图内容），而在 Demo 结果网格自己的布局代码。

## 二、根因：只约束高度的 frame + `scaledToFill`

出问题的写法（修复前）：

```swift
ZStack {
    if let thumb = item.thumbnail {
        Image(uiImage: thumb).resizable().scaledToFill()
    } else {
        Color.gray.opacity(0.2)
    }
}
.frame(height: 100).clipped().cornerRadius(6)
```

这段代码有三个连环坑：

1. **`.frame(height: 100)` 只钉住了高度，宽度是"透传"的**——frame modifier 不会把子视图的宽度钳制到网格列宽，而是把子视图自己报上来的宽度原样输出。
2. **`scaledToFill`（cover）会撑破提案尺寸**：为了铺满容器并保持宽高比，图片有一维必然超出布局提案；ZStack 的尺寸取子视图的实际尺寸，于是整个 cell 的宽度变成了"图片按高度 100 等比换算出来的宽度"。横版图宽、竖版图窄，每张图各不相同。
3. **`.clipped()` 裁的是已经被撑大的边界**：clipped 作用于它前面那个视图的 bounds，而那个 bounds 在第 2 步里已经涨到图片的宽度了——等于什么都没裁。

最终 `LazyVGrid` 收到的每个 cell 宽度都是各异的"图片宽高比 × 100"，行布局随之崩坏：宽图溢出、盖住邻居、顶出 padding，与截图现象完全吻合。

**为什么选择器里的 `MediaGridCell` 没事？** 它的写法是：

```swift
.frame(width: itemSize.width, height: itemSize.height)
.clipped()
```

宽、高**双向显式约束**，图片再怎么 scaledToFill，容器尺寸都不变，clipped 裁的就是真实的 cell 边界。`AlbumDropdown` 的封面图同理（`.frame(width: 56, height: 56)`）。所以这个 bug 是 Demo 结果网格独有的——一个由"图片内容决定容器尺寸"还是"容器尺寸决定裁剪范围"的经典 SwiftUI 布局方向问题。

**为什么之前没暴露？** 占位分支（`Color.gray`）永远填满提案尺寸、不会溢出；只有缩略图真正加载出来（选中携带回 Demo 的 `MediaItem` 实例上带着选择器里已加载的 `thumbnail`），这个坑才会被踩响。

## 三、修复：让容器定义尺寸，图片只负责绘制

修复后的写法：

```swift
Color.gray.opacity(0.2)
    .frame(height: 100)
    .frame(maxWidth: .infinity)          // ① 容器 = 网格列宽 × 100，与图片无关
    .overlay {                           // ② 图片放 overlay：绘制不参与布局
        if let thumb = item.thumbnail {
            Image(uiImage: thumb)
                .resizable()
                .scaledToFill()
        }
    }
    .clipShape(RoundedRectangle(cornerRadius: 6))  // ③ 真实裁剪到 cell 圆角矩形
```

三个要点对应上面三个坑：

1. **容器尺寸由 `Color` + frame 决定**：`Color` 天生接受任何提案尺寸，`maxWidth: .infinity` 撑满网格列宽，高度 100——容器尺寸完全摆脱图片影响。
2. **图片放进 `overlay`**：overlay 的内容不参与布局测量，图再宽也不会把容器撑大；`scaledToFill` 的溢出部分只是"画到容器外面"。
3. **`clipShape(RoundedRectangle)` 收口**：作用于整个复合视图的真实 bounds，把溢出部分和圆角一次性裁干净（顺带替代了已废弃的 `.cornerRadius`）。

这个模式是 SwiftUI 里"封面图/缩略图"的标准写法：**尺寸归容器，内容归 overlay，裁剪归 clipShape**，三者职责分离，互不越界。

## 四、经验总结

1. **`scaledToFill` 的图片永远不要直接参与布局**。要么给它双向 `frame`（`.frame(width:height:)` + `.clipped()`），要么用"Color/Rectangle 容器 + `.overlay` + `.clipShape`"模式。只写 `.frame(height:)` 再 `.clipped()` 是最常见变体——clipped 裁不到溢出，形同虚设。
2. **判断有没有这个坑，看容器尺寸由谁决定**：把 `Image` 换成一张超宽的图在脑内过一遍布局——如果容器会被撑大，就是有坑。占位图（Color）测试不出来，因为它不溢出；必须用真实图片。
3. **同一个数据在不同视图里表现不同时，优先怀疑视图布局而非数据**：这次"选择器里正常、Demo 里错乱"就是最快定位到 Demo 自身代码的线索。

## 附：相关文件

- 修复：`MatisseSwift/Demo/MatisseDemo/MatisseDemoApp.swift`（结果网格 cell）
- 同模式但正确的参照：`Sources/MatisseSwift/Views/MediaGridCell.swift`、`Sources/MatisseSwift/Views/AlbumDropdown.swift`（双向 frame + clipped）
