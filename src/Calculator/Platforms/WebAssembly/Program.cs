using System.Threading.Tasks;
using Uno.UI.Composition.Skia;
using Uno.UI.Composition.WebGpu;
using Uno.UI.Hosting;

[assembly: System.Runtime.Versioning.SupportedOSPlatform("browser")]

namespace CalculatorApp
{
	public class Program
	{
		public static async Task Main(string[] args)
		{
			App.InitializeLogging();

			// The native callbacks must be available before the first calculator is created
			await CalculationManager.NativeDispatch.InitializeExports();

			var host = UnoPlatformHostBuilder.Create()
				.App(() => new App())
				// Backends are tried in order: browsers without WebGPU use Skia
				.GraphicsBackend(WebGpuBackend.CreateGraphicsProvider())
				.GraphicsBackend(SkiaBackend.CreateGraphicsProvider())
				.UseWebAssembly()
				.Build();

			await host.RunAsync();
		}
	}
}
