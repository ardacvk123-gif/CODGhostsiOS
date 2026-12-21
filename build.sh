set -e
brew install ninja cmake
python3 -m pip install -q --break-system-packages gdown
mkdir -p local/deps local/rexglue-sdk discs local/disc2_out out/Payload
gh release download v0.13.1 -R rexglue/rexglue-sdk -p "*mac*" -D local/deps
unzip -q local/deps/*mac*.zip -d local/rexglue-sdk
if [ ! -f local/rexglue-sdk/bin/rexglue ]; then mv local/rexglue-sdk/*/* local/rexglue-sdk/ 2>/dev/null || true; fi
gh release download v1.4.2 -R KhronosGroup/MoltenVK -p "MoltenVK-all.tar" -D local/deps
tar -xf local/deps/MoltenVK-all.tar -C local/deps
python3 -m gdown --fuzzy "$DISC1_URL" -O discs/disc1.iso
sleep 10
python3 -m gdown --fuzzy "$DISC2_URL" -O discs/disc2.iso
python3 stage.py discs/disc1.iso
python3 tools/extract_install_content.py discs/disc2.iso local/disc2_out
rm -rf discs
(cd local && "$PWD/rexglue-sdk/bin/rexglue" codegen codghosts_manifest.toml)
GH="https://""github.com"
git clone --branch v0.13.1 --recurse-submodules "$GH/rexglue/rexglue-sdk.git" local/rexglue-source
for p in runtime-patches/*.patch; do git -C local/rexglue-source apply "$PWD/$p"; done
cmake -S local/rexglue-source -B local/rex-out -G Ninja -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_ARCHITECTURES=arm64
cmake --build local/rex-out
cmake -S ios-app -B out/app -G Ninja -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_ARCHITECTURES=arm64 -DREXGLUE_SDK="$PWD/local/rexglue-sdk" -DREXGLUE_IOS_SOURCE="$PWD/local/rexglue-source"
cmake --build out/app
cp -R out/app/*.app out/Payload/
(cd out && zip -qry codghosts.ipa Payload)
