# 📌 Lab Service Switcher (Exchange / SharePoint)

A tiny PowerShell automation script that lets you **flip a single lab server between “SharePoint mode” and “Exchange mode”** with one command (or a desktop shortcut).

I built this for a constrained lab where **Domain Controller + SQL + SharePoint + Exchange** all run on the **same Windows Server VM** with limited RAM. Running both workloads together makes the VM unusable, so this script:

- ✔️ Turns **SharePoint + SQL ON** and **Exchange OFF**
- ✔️ Turns **Exchange ON** and **SharePoint + SQL OFF**
- ✔️ Or **stops everything** to free RAM

This is for **personal labs and IT learning**, not production.

---

## ⭐ Features

- Simple menu:
  - `1` → SharePoint mode  
  - `2` → Exchange mode  
  - `3` → Stop all heavy services  
  - `4` → Exit
- Automatically starts/stops the correct services
- Helps run large workloads on low-RAM hardware (like a 32 GB laptop)
- Tested on:
  - Windows Server 2022  
  - SQL Server 2022  
  - SharePoint Subscription Edition  
  - Exchange Server 2019 CU14  
  - ADA25 lab environment

---

## 🛠️ Requirements

- Windows Server 2016/2019/2022
- Exchange Server (2016/2019)
- SQL Server (default instance `MSSQLSERVER`)
- SharePoint Server (Subscription Edition)
- PowerShell 5.1+
- Run as **Administrator**

⚠️ **Lab only — NOT for production**

---

## 📥 Installation

Clone the repo:

```powershell
git clone https://github.com/chowena25/lab-service-switcher.git
```

Or manually download the script from:

```
src/LabServiceSwitcher.ps1
```

Allow script execution (optional):

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

---

## ▶️ Usage (run from PowerShell)

1. Open **PowerShell as Administrator**
2. Navigate to the script location:

```powershell
cd C:\Users\<YourName>\Desktop
```

3. Run it:

```powershell
.\LabServiceSwitcher.ps1
```

4. Choose a mode:

```
1 → SharePoint mode
2 → Exchange mode
3 → Stop all heavy services
4 → Exit
```

---

## 💡 Optional: Create a desktop shortcut

Shortcut target:

```
C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%UserProfile%\Desktop\LabServiceSwitcher.ps1"
```

Enable **"Run as administrator"** in shortcut properties.

---

## 📂 Repository structure

```
lab-service-switcher/
│  README.md
│
└─ src/
      LabServiceSwitcher.ps1
```

---

## 🔒 Disclaimer

This script is provided “as-is” for IT learning and testing only.  
Do not use it in production systems.
