#!/bin/bash
# شغّله على ماك فيه Xcode:  chmod +x build.sh && ./build.sh
set -e
NAME=LocationMock
rm -rf build $NAME.xcframework

for SDK in "iOS:generic/platform=iOS" "Sim:generic/platform=iOS Simulator"; do
  TAG="${SDK%%:*}"; DEST="${SDK#*:}"
  xcodebuild archive \
    -scheme $NAME \
    -destination "$DEST" \
    -archivePath "build/$TAG.xcarchive" \
    SKIP_INSTALL=NO \
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
    -derivedDataPath build/dd
done

xcodebuild -create-xcframework \
  -framework "build/iOS.xcarchive/Products/Library/Frameworks/$NAME.framework" \
  -framework "build/Sim.xcarchive/Products/Library/Frameworks/$NAME.framework" \
  -output $NAME.xcframework

echo "Done: $NAME.xcframework"
echo "Device dylib binary: build/iOS.xcarchive/Products/Library/Frameworks/$NAME.framework/$NAME"
