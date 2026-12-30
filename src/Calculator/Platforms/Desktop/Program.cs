using System;
using System.IO;
using System.Runtime.CompilerServices;
using Uno.UI.Hosting;

namespace CalculatorApp
{
	internal class Program
	{
		[STAThread]
		public static void Main(string[] args)
		{
			App.InitializeLogging();

			var host = UnoPlatformHostBuilder.Create()
				.App(() => new App())
				.UseX11()
				.UseLinuxFrameBuffer()
				.UseMacOS()
				.UseWin32()
				.Build();

			host.Run();
		}

		/// <summary>
		/// In a macOS application the assets and the native libraries are in Contents/Resources,
		/// but the base directory of a native AOT executable is its own folder, Contents/MacOS.
		/// This is a module initializer because Uno loads the ICU libraries in its own one, before Main.
		/// The initializers of the project run before the generated ones.
		/// </summary>
		[ModuleInitializer]
		internal static void UseBundleResources()
		{
			var contents = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, ".."));
			var resources = Path.Combine(contents, "Resources");

			if (OperatingSystem.IsMacOS() && Path.GetFileName(contents) == "Contents" && Directory.Exists(resources))
			{
				// Without a trailing separator, as Uno appends "Resources" to the parent of this directory to find the assets
				AppContext.SetData("APP_CONTEXT_BASE_DIRECTORY", resources);
			}
		}
	}
}
