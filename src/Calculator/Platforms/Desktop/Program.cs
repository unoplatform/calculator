using System;
using System.IO;
using Uno.UI.Hosting;

namespace CalculatorApp
{
	internal class Program
	{
		[STAThread]
		public static void Main(string[] args)
		{
			UseBundleResources();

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
		/// </summary>
		private static void UseBundleResources()
		{
			var contents = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, ".."));
			var resources = Path.Combine(contents, "Resources");

			if (Path.GetFileName(contents) == "Contents" && Directory.Exists(resources))
			{
				AppContext.SetData("APP_CONTEXT_BASE_DIRECTORY", resources + Path.DirectorySeparatorChar);
			}
		}
	}
}
