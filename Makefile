.PHONY: build test app run dmg clean

build:
	swift build

test:
	swift test

app:
	./scripts/build-app.sh

dmg:
	./scripts/build-dmg.sh

run: app
	open -n build/Stopwatch.app

clean:
	swift package clean
	rm -rf build