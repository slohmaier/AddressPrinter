using System.Windows;
using System.Windows.Input;

namespace AddressPrinter;

public partial class AddressBookDialog : Window
{
    private readonly List<Recipient> _recipients;

    public AddressBookDialog()
    {
        InitializeComponent();
        Loaded += (_, _) => { bool dark = ThemeManager.Resolve(SettingsService.LoadSettings().Theme) == "dark"; ThemeHelper.SetDarkTitleBar(this, dark); ThemeManager.ThemeApplied += ReapplyTheme; Closed += (_, _) => ThemeManager.ThemeApplied -= ReapplyTheme; };
        _recipients = SettingsService.LoadAddressBook();
        RefreshList();
    }

    private void RefreshList()
    {
        AddressListBox.ItemsSource = null;
        AddressListBox.ItemsSource = _recipients;
    }

    private void ReapplyTheme()
    {
        bool dark = ThemeManager.Resolve(SettingsService.LoadSettings().Theme) == "dark";
        ThemeHelper.SetDarkTitleBar(this, dark);
    }

    public Recipient? SelectedRecipient =>
        AddressListBox.SelectedItem as Recipient;

    private void PrintButton_Click(object sender, RoutedEventArgs e)
    {
        if (SelectedRecipient is not Recipient recipient)
        {
            MessageBox.Show(this,
                Localization.Get("AddressBook.NoSelectionMsg"),
                Localization.Get("AddressBook.NoSelectionTitle"),
                MessageBoxButton.OK,
                MessageBoxImage.Information);
            return;
        }

        var main = Owner as MainWindow;
        var settings = main?.Settings ?? new LabelSettings();
        PrintService.PrintRecipientLabel(settings.PrinterName, settings, recipient);
    }

    private void EditButton_Click(object sender, RoutedEventArgs e)
    {
        EditSelected();
    }

    private void AddressListBox_MouseDoubleClick(object sender, MouseButtonEventArgs e)
    {
        EditSelected();
    }

    private void AddressListBox_PreviewKeyDown(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.F2)
        {
            EditSelected();
            e.Handled = true;
        }
    }

    private void EditSelected()
    {
        if (SelectedRecipient is not Recipient recipient)
        {
            MessageBox.Show(this,
                Localization.Get("AddressBook.NoSelectionMsg"),
                Localization.Get("AddressBook.NoSelectionTitle"),
                MessageBoxButton.OK,
                MessageBoxImage.Information);
            return;
        }

        var dialog = new AddressDialog(recipient) { Owner = this };
        if (dialog.ShowDialog() == true && dialog.Result is Recipient updated)
        {
            int index = _recipients.IndexOf(recipient);
            if (index >= 0)
            {
                _recipients[index] = updated;
                SettingsService.SaveAddressBook(_recipients);
                RefreshList();
                AddressListBox.SelectedIndex = index;
            }
        }
    }

    private void DeleteButton_Click(object sender, RoutedEventArgs e)
    {
        if (SelectedRecipient is not Recipient recipient)
        {
            MessageBox.Show(this,
                Localization.Get("AddressBook.NoSelectionMsg"),
                Localization.Get("AddressBook.NoSelectionTitle"),
                MessageBoxButton.OK,
                MessageBoxImage.Information);
            return;
        }

        var result = MessageBox.Show(this,
            Localization.Get("AddressBook.DeleteConfirm", recipient.Name),
            Localization.Get("AddressBook.DeleteTitle"),
            MessageBoxButton.YesNo,
            MessageBoxImage.Question);
        if (result == MessageBoxResult.Yes)
        {
            _recipients.Remove(recipient);
            SettingsService.SaveAddressBook(_recipients);
            RefreshList();
        }
    }

    private void CloseButton_Click(object sender, RoutedEventArgs e)
    {
        Close();
    }
}
