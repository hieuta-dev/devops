PROJECT_DIR="$(pwd)"
BUILD_DIR="$(mktemp -d)"

mkdir -p "$BUILD_DIR/python"

python3 -m pip install \
  --platform manylinux2014_x86_64 \
  --implementation cp \
  --python-version 3.12 \
  --only-binary=:all: \
  --target "$BUILD_DIR/python" \
  -r "$PROJECT_DIR/requirements.txt"

cd "$BUILD_DIR"

zip -r certbot-layer.zip python/

cp certbot-layer.zip "$PROJECT_DIR/"

cd "$PROJECT_DIR"