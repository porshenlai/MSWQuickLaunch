### 1. Locate your Compiler (`csc.exe`)

On Windows Server 2025, the compiler is typically located in the .NET 4.0 directory. Open a command prompt and verify this path:
`C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe`

---

### 2. The JSON Configuration (`menu.json`)

Create a file named `menu.json`. This makes your menu easily organizable.

```json
{
  "Items": [
    { "Label": "Notepad", "Path": "notepad.exe" },
    { "Label": "PowerShell", "Path": "powershell.exe" },
    { "Label": "---", "Path": "" }, 
    { "Label": "Exit", "Path": "EXIT" }
  ]
}

```

---

### 3. The C# Code (`QuickLaunch.cs`)

This code uses `NotifyIcon` for the tray and `ContextMenu` for the GUI. It handles the JSON parsing natively without external libraries (using `JavaScriptSerializer` available in System.Web.Extensions).

```csharp
using System;
using System.Drawing;
using System.Windows.Forms;
using System.Diagnostics;
using System.IO;
using System.Web.Script.Serialization;
using System.Collections.Generic;

public class QuickLaunchApp : ApplicationContext {
    private NotifyIcon trayIcon;
    private string jsonPath = "menu.json";

    public QuickLaunchApp() {
        trayIcon = new NotifyIcon() {
            Icon = SystemIcons.Application,
            Visible = true,
            Text = "Quick Launch Menu"
        };
        
        // Right-click or Left-click triggers the menu
        trayIcon.MouseClick += (s, e) => {
            if (e.Button == MouseButtons.Left || e.Button == MouseButtons.Right) {
                ShowMenu();
            }
        };
    }

    void ShowMenu() {
        ContextMenu menu = new ContextMenu();
        try {
            string json = File.ReadAllText(jsonPath);
            var serializer = new JavaScriptSerializer();
            var data = serializer.Deserialize<Dictionary<string, List<Dictionary<string, string>>>>(json);

            foreach (var item in data["Items"]) {
                string label = item["Label"];
                string path = item["Path"];

                if (label == "---") {
                    menu.MenuItems.Add("-");
                } else {
                    menu.MenuItems.Add(label, (s, e) => {
                        if (path == "EXIT") Application.Exit();
                        else Process.Start(path);
                    });
                }
            }
        } catch (Exception ex) {
            menu.MenuItems.Add("Error loading JSON: " + ex.Message);
        }

        // Use reflection to show menu at mouse position (Win32 hack for NotifyIcon)
        typeof(NotifyIcon).GetMethod("ShowContextMenu", 
            System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic)
            .Invoke(trayIcon, null);
    }

    [STAThread]
    static void Main() {
        Application.Run(new QuickLaunchApp());
    }
}

```

---

### 4. Build with `csc.exe`

Open your command prompt in the folder where you saved the files. Run this exact command:

```cmd
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe /target:winexe /out:QuickLaunch.exe /r:System.Windows.Forms.dll,System.Drawing.dll,System.Web.Extensions.dll QuickLaunch.cs

```

**What these flags do:**

* `/target:winexe`: Prevents a console window from popping up when you run the app.
* `/r:...`: References the DLLs needed for the GUI and JSON parsing.
* `/out:QuickLaunch.exe`: Names your final executable.

---

### 5. Why this is the best performance choice:

* **Zero Footprint:** It uses about **8MB–12MB of RAM**.
* **Instant GUI:** It uses native Win32/WinForms menus which render instantly.
* **Easy Deployment:** You only need to copy `QuickLaunch.exe` and `menu.json` to any server.
