using System.Windows;
using System.Windows.Controls;

namespace AddressPrinter;

public partial class SettingsWindow : Window
{
    private readonly LabelSettings _settings;

    public SettingsWindow(LabelSettings settings)
    {
        InitializeComponent();
        Loaded += (_, _) => { ReapplyTheme(); ThemeManager.ThemeApplied += ReapplyTheme; Closed += (_, _) => ThemeManager.ThemeApplied -= ReapplyTheme; };
        _settings = settings;

        PrinterCombo.ItemsSource = PrintService.GetPrinters();
        PrinterCombo.Text = settings.PrinterName;

        foreach (ComboBoxItem item in ThemeCombo.Items)
        {
            if ((string)item.Tag == settings.Theme)
            {
                ThemeCombo.SelectedItem = item;
                break;
            }
        }

        foreach (ComboBoxItem item in LanguageCombo.Items)
        {
            if ((string)item.Tag == settings.Language)
            {
                LanguageCombo.SelectedItem = item;
                break;
            }
        }

        SenderNameBox.Text = settings.SenderName;
        SenderStreetBox.Text = settings.SenderStreet;
        SenderZipCityBox.Text = settings.SenderZipCity;
        WidthBox.Text = settings.LabelWidthMm.ToString("0.#");
        HeightBox.Text = settings.LabelHeightMm.ToString("0.#");
    }

    private void ReapplyTheme()
    {
        bool dark = ThemeManager.Resolve(_settings.Theme) == "dark";
        ThemeHelper.SetDarkTitleBar(this, dark);
    }

    private void SaveButton_Click(object sender, RoutedEventArgs e)
    {
        _settings.PrinterName = PrinterCombo.Text;
        _settings.SenderName = SingleLine(SenderNameBox.Text);
        _settings.SenderStreet = SingleLine(SenderStreetBox.Text);
        _settings.SenderZipCity = SingleLine(SenderZipCityBox.Text);

        if (double.TryParse(SingleLine(WidthBox.Text), out var w) && w > 0)
            _settings.LabelWidthMm = w;
        if (double.TryParse(SingleLine(HeightBox.Text), out var h) && h > 0)
            _settings.LabelHeightMm = h;

        _settings.Theme = (ThemeCombo.SelectedItem as ComboBoxItem)?.Tag as string ?? "system";
        _settings.Language = (LanguageCombo.SelectedItem as ComboBoxItem)?.Tag as string ?? "en";

        SettingsService.SaveSettings(_settings);
        ThemeManager.Apply(_settings.Theme);
        Localization.Apply(_settings.Language);
        DialogResult = true;
    }

    private void CancelButton_Click(object sender, RoutedEventArgs e)
    {
        DialogResult = false;
    }

    private static string SingleLine(string text)
    {
        return text.Replace("\r", " ").Replace("\n", " ").Trim();
    }
}