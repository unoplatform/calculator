# Uno Calculator

The Uno Calculator is a port of the [Windows Calculator](https://github.com/microsoft/calculator) to C# and to the [Uno Platform](https://platform.uno) for iOS, macOS, Android, WebAssembly, Windows and Linux.

The app provides standard, scientific, and programmer calculator functionality, as well as a set of converters between various units of measurement and currencies.

The Uno Calculator will regularly follow with the Windows Calculator updates. You can get it from the [App Store](https://apps.apple.com/us/app/uno-calculator/id1464736591), [Play Store](https://play.google.com/store/apps/details?id=uno.platform.calculator), [in your browser](https://calculator.platform.uno), [Snap Store for Linux](https://snapcraft.io/uno-calculator) and of course the original calculator on the [Microsoft Store](https://www.microsoft.com/store/apps/9WZDNCRFHVN5).

[![Build Status](https://uno-platform.visualstudio.com/Uno%20Platform/_apis/build/status/Uno%20Platform/Calculator%20CI?branchName=uno)](https://uno-platform.visualstudio.com/Uno%20Platform/_build?definitionId=55&_a=summary)

 ![Calculator Screenshot](docs/Images/CalculatorScreenshot.png)

## Features
- Standard Calculator functionality which offers basic operations and evaluates commands immediately as they are entered.
- Scientific Calculator functionality which offers expanded operations and evaluates commands using order of operations.
- Programmer Calculator functionality which offers common mathematical operations for developers including conversion between common bases.
- Date Calculation functionality which offers the difference between two dates, as well as the ability to add/subtract years, months and/or days to/from a given input date.
- Calculation history and memory capabilities.
- Conversion between many units of measurement.
- Currency conversion based on data retrieved from [Bing](https://www.bing.com).
- [Infinite precision](https://en.wikipedia.org/wiki/Arbitrary-precision_arithmetic) for basic
  arithmetic operations (addition, subtraction, multiplication, division) so that calculations
  never lose precision.

## Getting started
Prerequisites:
- Install the [.NET 11 SDK](https://dotnet.microsoft.com/download), and the workloads for the platforms to build: `dotnet workload install wasm-tools android ios`.
- Follow the [Uno Platform setup](https://platform.uno/docs/articles/get-started.html) for your editor.

The Calculator is a single project, [src/Calculator/Calculator.csproj](/src/Calculator/Calculator.csproj). The calculation engine is written in C++ and must be built first, with the script of the platform in [src/CalcManager](/src/CalcManager):

| Platform | Engine | Application |
| --- | --- | --- |
| WebAssembly | `build.sh`, with the version of [Emscripten](https://emscripten.org) used by .NET (see the script) | `-f net11.0-browserwasm` |
| Android | `build_android.sh`, with the Android NDK 28 or later | `-f net11.0-android` |
| iOS | `build_ios.sh` | `-f net11.0-ios` |
| macOS | `build_macos.sh` | `-f net11.0-desktop` |
| Linux | `build_linux.sh` | `-f net11.0-desktop` |
| Windows | `msbuild src\CalcManager.Win32\CalcManager.Win32.vcxproj /p:Platform=x64` | `-f net11.0-desktop` or `-f net11.0-windows10.0.26100` |

For instance on Linux:
```
git clone https://github.com/unoplatform/calculator
cd calculator/src/CalcManager
./build_linux.sh
cd ../Calculator
dotnet run -f net11.0-desktop
```

### Published applications
The published applications are fully trimmed, and compiled with NativeAOT. Windows and Linux arm use ReadyToRun: on Windows, the accessibility support of Uno Platform needs the built-in COM interop, that NativeAOT does not have. Trimming removes the types that are only used by bindings in the WebAssembly application: they need the `[Bindable]` attribute and public properties. Changes must be tested with a published application.

The WebAssembly application is compiled ahead of time for the methods listed in `src/Calculator/Platforms/WebAssembly/aot.profile`. To update the profile after a significant change:
1. Run `dotnet publish -f net11.0-browserwasm -c Release -p:UnoGenerateAotProfile=true`.
1. Serve the published `wwwroot` folder, open the application, and use each mode.
1. Press Alt+Shift+P to download the new `aot.profile`, then replace the existing file.

The browser renders with WebGPU, and with WebGL when WebGPU is not available.

## Contributing
We ❤ contributions. The team encourages community feedback and contributions. Please follow our [contributing guidelines](CONTRIBUTING.md).

If Calculator is not working properly, please [file an issue](https://github.com/nventive/calculator/issues).

## Reporting Security Issues
Security issues and bugs should be reported through the [GitHub security tab](https://github.com/nventive/calculator/security).
