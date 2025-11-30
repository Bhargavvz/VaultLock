<p align="center">
  <img src="assets/icon.png" alt="VaultLock Logo" width="120" height="120"/>
</p>

<h1 align="center">🔐 VaultLock</h1>

<p align="center">
  <strong>Your Passwords. Your Control. Zero Compromise.</strong>
</p>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#security">Security</a> •
  <a href="#installation">Installation</a> •
  <a href="#usage">Usage</a> •
  <a href="#contributing">Contributing</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-blue?style=for-the-badge" alt="Platform"/>
  <img src="https://img.shields.io/badge/Flutter-3.9+-02569B?style=for-the-badge&logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Encryption-AES--256--GCM-green?style=for-the-badge&logo=letsencrypt" alt="Encryption"/>
  <img src="https://img.shields.io/badge/Version-2.0.0-orange?style=for-the-badge" alt="Version"/>
  <img src="https://img.shields.io/badge/License-MIT-purple?style=for-the-badge" alt="License"/>
</p>

---

## 🌟 Overview

**VaultLock** is a modern, secure, and beautifully designed password manager built with Flutter. All your sensitive data stays **100% offline** on your device—encrypted with military-grade AES-256-GCM encryption. No servers. No subscriptions. No compromises.

---

## ✨ Features

<table>
<tr>
<td width="50%">

### 🔒 Security First
- **AES-256-GCM** encryption
- **PBKDF2-SHA256** key derivation (10,000 iterations)
- **Biometric authentication** (Face ID / Fingerprint)
- **Zero-knowledge architecture** — we never see your data

</td>
<td width="50%">

### 🎨 Modern Experience
- **Beautiful dark/light themes**
- **Intuitive Material Design 3 UI**
- **Smooth animations** throughout
- **3-page onboarding** for new users

</td>
</tr>
<tr>
<td width="50%">

### 📱 Core Features
- ⭐ **Favorites** — Quick access to important passwords
- 🔍 **Smart Search** — Find entries instantly
- 📊 **Password Strength Meter** — Visual security feedback
- 🔑 **Secure Password Generator** — Create strong passwords

</td>
<td width="50%">

### 🛡️ Advanced Tools
- 🔬 **Security Audit** — Identify weak passwords
- 📤 **Encrypted Export** — Secure backup sharing
- 📥 **Import Support** — Migrate from other managers
- 🔄 **Auto-lock** — Automatic protection

</td>
</tr>
</table>

---

## 🔐 Security Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        VaultLock Security                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   ┌─────────────┐    ┌─────────────┐    ┌─────────────┐         │
│   │   Master    │───▶│   PBKDF2    │───▶│  256-bit    │         │
│   │  Password   │    │  SHA-256    │    │    Key      │         │
│   └─────────────┘    │ (10K iter)  │    └──────┬──────┘         │
│                      └─────────────┘           │                │
│                                                ▼                │
│   ┌─────────────┐    ┌─────────────┐    ┌─────────────┐         │
│   │  Plaintext  │───▶│  AES-256    │───▶│  Encrypted  │         │
│   │    Data     │    │    GCM      │    │    Data     │         │
│   └─────────────┘    └─────────────┘    └──────┬──────┘         │
│                                                │                │
│                                                ▼                │
│                                        ┌─────────────┐          │
│                                        │   SQLite    │          │
│                                        │  Database   │          │
│                                        │  (Local)    │          │
│                                        └─────────────┘          │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Why VaultLock is Secure

| Feature | Description |
|---------|-------------|
| **Offline Storage** | All data stays on your device. No cloud sync = no cloud breaches |
| **AES-256-GCM** | Same encryption standard used by governments and military |
| **PBKDF2 Key Derivation** | Makes brute-force attacks computationally infeasible |
| **Biometric Lock** | Additional layer with device-native security |
| **No Analytics** | Zero tracking, zero telemetry, zero data collection |

---

## 📱 Screenshots

<p align="center">
  <i>Screenshots coming soon...</i>
</p>

---

## 🚀 Installation

### Prerequisites

- Flutter SDK 3.9+
- Android Studio / Xcode
- Git

### Quick Start

```bash
# Clone the repository
git clone https://github.com/Bhargavvz/VaultLock.git

# Navigate to project directory
cd VaultLock

# Install dependencies
flutter pub get

# Run the app
flutter run

# Build release APK
flutter build apk --release
```

### Build Outputs

| Platform | Command | Output Location |
|----------|---------|-----------------|
| Android APK | `flutter build apk` | `build/app/outputs/flutter-apk/` |
| Android Bundle | `flutter build appbundle` | `build/app/outputs/bundle/` |
| iOS | `flutter build ios` | `build/ios/iphoneos/` |

---

## 📖 Usage

### Getting Started

1. **Launch VaultLock** — Complete the 3-page onboarding
2. **Create Master Password** — This is your only key (remember it!)
3. **Enable Biometrics** — Optional but recommended
4. **Start Adding Passwords** — Use the + button

### Pro Tips

| Tip | Description |
|-----|-------------|
| 🔑 **Use the Generator** | Let VaultLock create strong, unique passwords |
| ⭐ **Mark Favorites** | Quick access to frequently used entries |
| 🔍 **Search Smart** | Search by name, username, or website |
| 📤 **Regular Backups** | Export your vault periodically |
| 🔬 **Run Security Audits** | Check for weak or reused passwords |

---

## 🛠️ Tech Stack

| Category | Technology |
|----------|------------|
| **Framework** | Flutter 3.9+ |
| **Language** | Dart |
| **State Management** | Provider |
| **Database** | SQLite (sqflite) |
| **Encryption** | AES-256-GCM (encrypt + pointycastle) |
| **Secure Storage** | flutter_secure_storage |
| **Biometrics** | local_auth |
| **UI/UX** | Material Design 3, Google Fonts |

---

## 📁 Project Structure

```
lib/
├── core/               # Core utilities & services
│   ├── constants/      # App themes, colors, constants
│   └── services/       # Database, encryption services
├── models/             # Data models
├── providers/          # State management
├── screens/            # UI screens
│   ├── add_edit/       # Add/Edit password
│   ├── home/           # Main vault screen
│   ├── onboarding/     # First launch experience
│   ├── security_audit/ # Password security checker
│   ├── settings/       # App settings
│   └── view_password/  # Password details
└── widgets/            # Reusable UI components
```

---

## 🤝 Contributing

Contributions are welcome! Here's how you can help:

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-feature`)
3. **Commit** your changes (`git commit -m 'Add amazing feature'`)
4. **Push** to the branch (`git push origin feature/amazing-feature`)
5. **Open** a Pull Request

### Guidelines

- Follow Flutter/Dart best practices
- Write meaningful commit messages
- Update documentation as needed
- Test thoroughly before submitting

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Bhargav**
- GitHub: [@Bhargavvz](https://github.com/Bhargavvz)

---

<p align="center">
  <strong>⭐ Star this repo if VaultLock helps keep your passwords safe!</strong>
</p>

<p align="center">
  Made with ❤️ and Flutter
</p>
