using Uno.UI.Hosting;

namespace CalculatorApp.iOS
{
	public class EntryPoint
	{
		// This is the main entry point of the application.
		public static void Main(string[] args)
		{
			App.InitializeLogging();

			// Settings moved to a new store in Uno Platform 7, keep the ones saved by earlier versions
			Uno.Storage.ApplicationDataMigrator.MigrateSettings();

			var host = UnoPlatformHostBuilder.Create()
				.App(() => new App())
				.UseAppleUIKit()
				.Build();

			host.Run();
		}
	}
}
