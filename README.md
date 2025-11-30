# VaultLock

<p align="center">
  <img src="assets/icon/app_icon.png" alt="VaultLock Logo" width="120" height="120">
</p>

<p align="center">
  <strong>Your Digital Fortress for Passwords</strong>
</p>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#security">Security</a> •
  <a href="#installation">Installation</a> •
  <a href="#usage">Usage</a> •
  <a href="#contributing">Contributing</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Android-green?style=flat-square" alt="Platform">
  <img src="https://img.shields.io/badge/Flutter-3.0+-blue?style=flat-square" alt="Flutter">
  <img src="https://img.shields.io/badge/Encryption-AES--256--GCM-red?style=flat-square" alt="Encryption">
  <img src="https://img.shields.io/badge/License-MIT-yellow?style=flat-square" alt="License">
  <img src="https://img.shields.io/badge/Version-2.0.0-purple?style=flat-square" alt="Version">
</p>

---

## About

VaultLock is a secure, offline password manager that uses **AES-256-GCM encryption** — the same military-grade standard used by governments and banks worldwide. Your master password creates a unique encryption key through PBKDF2 with 10,000 iterations, and each password is individually encrypted with a unique nonce.

**Your data stays on YOUR device.** No servers. No cloud. No tracking. Not even the developer can access your passwords.

---

## Features

| Feature | Description |
|---------|-------------|
| 🔐 **AES-256-GCM Encryption** | Military-grade encryption protects every password |
| 👆 **Biometric Authentication** | Unlock instantly with fingerprint or face recognition |
| 📴 **100% Offline** | Your data never leaves your device |
| ⏱️ **Auto-lock Protection** | Automatically locks after configurable inactivity |
| 🎲 **Password Generator** | Create strong, random passwords with customizable options |
| 📊 **Security Audit** | Analyze password strength, find weak & reused passwords |
| ⭐ **Favorites** | Quick access to frequently used passwords |
| 📁 **Categories** | Organize by type (Social, Finance, Work, Shopping, etc.) |
| 💾 **Encrypted Backup** | Export and import your vault with password protection |
| 🌙 **Dark Mode** | Beautiful UI with light and dark themes |
| 🔍 **Smart Search** | Quickly find any password |
| 📋 **Auto-clear Clipboard** | Automatically clears copied passwords after 30 seconds |

---

## Security

VaultLock implements industry-standard cryptographic practices:

```
┌─────────────────────────────────────────────────────────────┐
│                    SECURITY ARCHITECTURE                     │
├─────────────────────────────────────────────────────────────┤
│  Master Password                                             │
│       │                                                      │
│       ▼                                                      │
│  ┌─────────────────┐                                        │
│  │  PBKDF2-SHA256  │  ◄── 256-bit Random Salt               │
│  │  10,000 iterations                                       │
│  └────────┬────────┘                                        │
│           │                                                  │
│           ▼                                                  │
│  ┌─────────────────┐                                        │
│  │  Derived Key    │                                        │
│  └────────┬────────┘                                        │
│           │                                                  │
│           ▼                                                  │
│  ┌─────────────────┐      ┌─────────────────┐              │
│  │  AES-256-GCM    │ ◄──► │  96-bit Nonce   │              │
│  │  Encryption     │      │  (per operation) │              │
│  └────────┬────────┘      └─────────────────┘              │
│           │                                                  │
│           ▼                                                  │
│  ┌─────────────────┐                                        │
│  │  Encrypted Data │  ──► Stored in SQLite                  │
│  └─────────────────┘                                        │
└─────────────────────────────────────────────────────────────┘
```

### Technical Specifications

| Component | Implementation |
|-----------|---------------|
| **Encryption Algorithm** | AES-256-GCM (Galois/Counter Mode) |
| **Key Derivation** | PBKDF2-SHA256 |
| **Iterations** | 10,000 |
| **Salt** | 256-bit cryptographically random |
| **Nonce/IV** | 96-bit unique per encryption |
| **Authentication Tag** | 128-bit (GCM) |
| **Local Storage** | SQLite with encrypted fields |
| **Key Storage** | Android Keystore / iOS Keychain |

### Why These Choices?

- **AES-256-GCM**: Provides both confidentiality AND integrity. If anyone tampers with your data, decryption will fail.
- **PBKDF2 with 10K iterations**: Makes brute-force attacks computationally expensive.
- **Unique nonce per encryption**: Even identical passwords produce different ciphertexts.
- **No cloud sync**: Eliminates the risk of server-side breaches entirely.

---

## Screenshots

<p align="center">
  <i>Coming soon</i>
</p>

---

## Installation

### Download APK

Download the latest release from the [Releases](https://github.com/Bhargavvz/VaultLock/releases) page.

### Build from Source

**Requirements:**
- Android 6.0 (API 23) or higher
- Flutter 3.0 or higher
- Android Studio / VS Code

```bash
# Clone the repository
git clone https://github.com/Bhargavvz/VaultLock.git

# Navigate to project directory
cd VaultLock

# Install dependencies
flutter pub get

# Build release APK
flutter build apk --release
```

The APK will be available at:
```
build/app/outputs/flutter-apk/app-release.apk
```

---

## Usage

### Getting Started

1. **Create Master Password** - On first launch, create a strong master password. This is the ONLY password you need to remember.

2. **Add Passwords** - Tap the **+** button to add new entries. Fill in the title, username, password, and optional URL/notes.

3. **Organize** - Use categories (Social, Finance, Work, etc.) and favorites to keep things organized.

4. **Generate Passwords** - Use the built-in generator to create strong, random passwords.

5. **Security Audit** - Go to Settings → Security Audit to find weak, reused, or old passwords.

6. **Backup Regularly** - Export your encrypted vault from Settings → Export. Store the backup file safely.

### Tips

- Use a **passphrase** (e.g., "correct-horse-battery-staple") for your master password — easy to remember, hard to crack.
- Enable **biometrics** for convenient daily access.
- Set **auto-lock** to 1-5 minutes for best security.
- **Backup** your vault before changing phones or updating the app.

---

## Important Notice

> ⚠️ **There is NO password recovery.**
>
> If you forget your master password, your data **cannot be recovered**. This is by design — it ensures that no one, not even the developer, can access your passwords.
>
> **Always remember your master password and keep regular encrypted backups.**

---

## Tech Stack

- **Framework**: Flutter 3.x
- **Language**: Dart
- **Database**: SQLite (sqflite)
- **Encryption**: PointyCastle
- **Secure Storage**: flutter_secure_storage
- **Biometrics**: local_auth
- **State Management**: Provider

---

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## Author

<p align="center">
  Built with ❤️ by <a href="https://github.com/Bhargavvz">Bhargav</a>
</p>

<p align="center">
  <i>Your passwords, your control.</i>
</p>

---

<p align="center">
  <sub>If you found this project useful, consider giving it a ⭐</sub>
</p>
