# Calculator on Uno's UWP host (`Uno.Calculator.Uwp`)

Runs `Uno.Calculator` on Uno's UWP CoreWindow host (`Uno.UI.Runtime.Uwp`) for Xbox in Developer Mode and Windows
desktop. Same recipe as the WinUI Gallery's `WinUIGallery.Uwp`:

- `build-local.ps1` publishes the desktop target of `Uno.Calculator` (framework-dependent) to `obj\CalcPayload\`, and
  this head packages it as content. `Program.cs` loads the payload through `AssemblyLoadContext.Resolving`.
- Every Uno assembly comes from a checkout of the host branch (`-UnoHostSrcDir`, default
  `D:\Work\uno\uno-worktrees\skia-uwp-host-calc\src`), not from the Uno.WinUI package.
- The native engine is rebuilt with a static CRT (`uno\native\build-win32.bat static`): the desktop DLL needs the
  VC++ redistributable, which Xbox doesn't have.

`Uno.Calculator` needs an Uno.Sdk close to the host branch, so its `global.json` is on 7.1.0-dev.61.

```powershell
.\build-local.ps1 -Configuration Release   # loose layout, registered and launched on this PC
.\build-local.ps1 -Msix                    # signed .msix under AppPackages (CN=UnoUwpHostSampleTest)
.\deploy-xbox.ps1 -XboxIp <console ip>
```
