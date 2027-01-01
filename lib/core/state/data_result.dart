/// A repository value together with its data-source metadata.
class DataResult<T> {
  final T value;
  final bool fromCache;

  const DataResult(this.value, {this.fromCache = false});
}
