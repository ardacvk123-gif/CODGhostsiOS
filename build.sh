set -e
brew install ninja cmake
python3 -m pip install -q --break-system-packages gdown
mkdir -p local/deps local/rexglue-sdk discs local/disc2_out out/Payload
gh release download v0.13.1 -R rexglue/rexglue-sdk -p "*mac*" -D local/deps
unzip -q local/deps/*mac*.zip -d local/rexglue-sdk
