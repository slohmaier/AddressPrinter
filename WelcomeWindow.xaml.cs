using System.Globalization;
using System.Windows;

namespace AddressPrinter;

public partial class WelcomeWindow : Window
{
    private readonly LabelSettings _settings;

    public WelcomeWindow(LabelSettings settings)
    {
        InitializeComponent();
        Loaded += (_, _) =>
        {
            ReapplyTheme();
            ThemeManager.ThemeApplied += ReapplyTheme;
            Closed += (_, _) => ThemeManager.ThemeApplied -= ReapplyTheme;
        };

        _settings = settings;
        PrinterCombo.ItemsSource = PrintService.GetPrinters();
        PrinterCombo.Text = settings.PrinterName;
        WidthBox.Text = settings.LabelWidthMm.ToString("0.#");
        HeightBox.Text = settings.LabelHeightMm.ToString("0.#");
        PrinterCombo.Focus();
    }

    private void ReapplyTheme()
    {
        bool dark = ThemeManager.Resolve(_settings.Theme) == "dark";
        ThemeHelper.SetDarkTitleBar(this, dark);
    }

    private void FinishButton_Click(object sender, RoutedEventArgs e)
    {
        if (!TryParseSize(WidthBox.Text, out var width) || !TryParseSize(HeightBox.Text, out var height))
        {
            MessageBox.Show(this,
                Localization.Get("Welcome.ValidationMsg"),
                Localization.Get("Welcome.ValidationTitle"),
                MessageBoxButton.OK,
                MessageBoxImage.Warning);
            return;
        }

        _settings.PrinterName = PrinterCombo.Text.Replace("\r", "").Replace("\n", "").Trim();
        _settings.LabelWidthMm = width;
        _settings.LabelHeightMm = height;
        Complete();
    }

    private void SkipButton_Click(object sender, RoutedEventArgs e)
    {
        Complete();
    }

    private void Complete()
    {
        _settings.FirstRunCompleted = true;
        SettingsService.SaveSettings(_settings);
        DialogResult = true;
    }

    private static bool TryParseSize(string text, out double value)
    {
        string normalized = text.Replace("\r", "").Replace("\n", "").Trim().Replace(',', '.');
        return double.TryParse(normalized, NumberStyles.Float, CultureInfo.InvariantCulture, out value) && value > 0;
    }
}
