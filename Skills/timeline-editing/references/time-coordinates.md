# 时间坐标

trim 使用源文件秒数。split、cut_ranges、move 和 caption 使用当前工程时间轴秒数。cut_ranges 针对一个原片段接受不重叠的半开区间。跨同一片段的多次精剪应尽量合并成一次 cut_ranges，避免依赖切开后才会生成的新片段 ID。
