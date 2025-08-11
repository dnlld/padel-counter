# Padel Counter

A professional iOS and Apple Watch app for tracking padel match scores with real-time synchronization.

## Quick Start

1. **Open the workspace**:
   ```bash
   open PadelCounter.xcworkspace
   ```

2. **Configure environment**:
   - Add your Supabase credentials to Info.plist
   - Set up the required database tables (see PROJECT.md)

3. **Build and run**:
   - Select PadelCounter scheme for iOS
   - Select PadelCounterWatch scheme for Apple Watch

## Features

- ⚡ Real-time score synchronization
- ⌚ Native Apple Watch app with complications
- 📱 Live Activities and Dynamic Island
- 🔗 Deep linking and match invitations
- 👥 Friend system and match sharing
- 📊 Event-sourced scoring system
- 🌐 External public scoreboards

## Documentation

See [PROJECT.md](PROJECT.md) for detailed setup instructions, architecture documentation, and deployment guidelines.

## Requirements

- iOS 17.0+
- watchOS 10.0+
- Xcode 15.0+
- Supabase account

## Architecture

- **iOS**: SwiftUI + MVVM + Combine
- **watchOS**: SwiftUI + WatchConnectivity
- **Backend**: Supabase (Auth, Database, Realtime)
- **State Management**: ObservableObject + @Published

## Support

For setup questions or technical support, see the detailed documentation in PROJECT.md.

---

Built with SwiftUI for iOS 17+ and watchOS 10+