sealed class AppResult<T> {
  const AppResult();
}

final class Ok<T> extends AppResult<T> {
  final T value;
  const Ok(this.value);
}

final class Err<T> extends AppResult<T> {
  final String message;
  const Err(this.message);
}
