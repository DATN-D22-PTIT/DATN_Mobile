# Performance Rules

Ban Claude cua `.cursor/rules/standards/performance.mdc`.

## Rebuild Optimization

- Uu tien `SelectorBase<T>` hon `ConsumerBase<T>` khi chi rebuild theo `status`.
- Dung `context.select()` khi chi watch mot field.
- Dung `context.read()` trong callbacks/event handlers.
- Khong dung `context.watch()` trong callbacks.
- Dung `const` constructors khi co the.

## Widget Structure

- Giu `build()` gon; tach `_buildXxx()` hoac widget rieng khi phuc tap.
- Tranh widget tree qua sau; khoang 4 level thi can can nhac tach.
- Body widget tach khoi screen entry widget.
- Initial data fetch trong `initState` qua `WidgetsBinding.instance.addPostFrameCallback`.

```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    context.read<XxxRepositories>().fetchItems();
  });
}
```

## Dispose

Dispose/cancel cac resource:

```dart
@override
void dispose() {
  _controller.dispose();
  _focusNode.dispose();
  _timer?.cancel();
  _subscription?.cancel();
  super.dispose();
}
```

## Async Safety

Sau `await` hoac post-frame callback, check mounted truoc khi dung `context`/`setState`:

```dart
await fetchData();
if (!mounted) return;
setState(() {});
```

## Rules

- Khong dung `setState` cho data thuoc provider.
- Khong rebuild full screen khi chi mot phan data thay doi.
- Dung `AppNetworkImage` cho network images.
- Dung `itemExtent` cho `ListView.builder` neu item co chieu cao co dinh.
- Mot widget mot trach nhiem.
