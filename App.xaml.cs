using System.Windows;

namespace AddressPrinter;

public partial class App : Application
{
    protected override void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);
        ShutdownMode = ShutdownMode.OnExplicitShutdown;

        if (e.Args.Any(a => a.Equals("--reset-settings", StringComparison.OrdinalIgnoreCase)))
            SettingsService.DeleteSettings();
        else if (e.Args.Any(a => a.Equals("--reset-welcome", StringComparison.OrdinalIgnoreCase)))
            SettingsService.ResetWelcome();

        var settings = SettingsService.LoadSettings();
        Localization.Apply(settings.Language);
        ThemeManager.Apply(settings.Theme);

        if (!settings.FirstRunCompleted)
        {
            var welcome = new WelcomeWindow(settings);
            welcome.ShowDialog();
            if (!settings.FirstRunCompleted)
            {
                settings.FirstRunCompleted = true;
                SettingsService.SaveSettings(settings);
            }
        }

        var main = new MainWindow();
        MainWindow = main;
        main.Show();
        ShutdownMode = ShutdownMode.OnMainWindowClose;
    }
}
