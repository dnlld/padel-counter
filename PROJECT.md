# Padel Counter - iOS & Apple Watch App

## 🎯 Vision

Build an iPhone + Apple Watch app that lets players track padel match scores effortlessly, share live scores, invite friends, and persist everything in Supabase. Add an external scoreboard that auto-updates in real time.

## 📱 Project Structure

```
PadelCounter/
├── PadelCounter.xcworkspace          # Main Xcode workspace
├── PadelCounter.xcodeproj/            # Xcode project
├── Package.swift                      # Swift Package Manager dependencies
│
├── PadelCounter/                      # iOS App Target
│   ├── App/
│   │   └── PadelCounterApp.swift      # Main iOS app entry point
│   ├── Views/
│   │   └── ContentView.swift          # Root SwiftUI view
│   ├── ViewModels/                    # iOS-specific view models
│   ├── Services/                      # iOS-specific services
│   └── Resources/
│       ├── Assets.xcassets/           # iOS app icons & assets
│       └── Info.plist                 # iOS app configuration
│
├── PadelCounterWatch Watch App/       # watchOS App Target
│   ├── App/
│   │   └── PadelCounterWatchApp.swift # Main watchOS app entry point
│   ├── Views/
│   │   └── WatchContentView.swift     # Root watch view
│   ├── Complications/                 # Watch complications
│   └── Resources/
│       ├── Watch Assets.xcassets/     # Watch app icons & assets
│       └── PadelCounterWatch-Watch-App-Info.plist
│
├── Shared/                           # Shared Code (iOS + watchOS)
│   ├── Models/
│   │   └── CoreModels.swift          # All data models
│   ├── Services/
│   │   ├── SupabaseService.swift     # Backend integration
│   │   └── WatchConnectivityService.swift # iOS ↔️ Watch communication
│   └── Utilities/                    # Shared utilities
│
├── Tests/                           # Unit & UI tests
└── PROJECT.md                       # This documentation
```

## 🏗️ Architecture

### **Core Technologies**
- **iOS**: SwiftUI, Swift 6, Observation/Combine
- **watchOS**: SwiftUI, WatchConnectivity (WCSession)
- **Backend**: Supabase (Auth, Postgres, Realtime, RLS, Edge Functions)
- **Real-time**: Supabase Realtime channels for live match updates
- **External Display**: Public web scoreboard page with real-time updates

### **Data Flow**
1. **Apple Watch** → sends scoring events via WatchConnectivity → **iPhone**
2. **iPhone** → applies points via Supabase Edge Functions → **Backend**
3. **Backend** → broadcasts updates via Realtime → **All connected clients**
4. **External Scoreboard** → subscribes to Realtime → displays live updates

## 📊 Data Model (Event-Sourced)

### Core Tables

```sql
-- User profiles (extends Supabase Auth)
create table profiles (
  user_id uuid primary key references auth.users on delete cascade,
  display_name text not null,
  avatar_url text
);

-- Matches
create table matches (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users,
  status text not null check (status in ('planned','live','finished')),
  rules jsonb not null default '{"sets_to_win":2,"golden_point":true,"tiebreak_to":7}',
  created_at timestamptz not null default now()
);

-- Match participants
create table match_participants (
  match_id uuid references matches on delete cascade,
  user_id uuid references auth.users on delete cascade,
  team text check (team in ('A','B')),
  role text not null check (role in ('owner','player','viewer')),
  joined_at timestamptz not null default now(),
  primary key (match_id, user_id)
);

-- Event sourcing for scoring
create table match_events (
  id bigint generated always as identity primary key,
  match_id uuid not null references matches on delete cascade,
  created_by uuid not null references auth.users,
  type text not null check (type in ('point','undo','state_correction')),
  payload jsonb not null, -- {"team":"A"|"B", "source":"watch"|"phone"}
  created_at timestamptz not null default now()
);

-- Current match state (computed from events)
create table match_state (
  match_id uuid primary key references matches on delete cascade,
  state jsonb not null, -- current game state
  updated_at timestamptz not null default now()
);

-- Friend system
create table friends (
  user_id uuid references auth.users on delete cascade,
  friend_user_id uuid references auth.users on delete cascade,
  status text not null check (status in ('pending','accepted','blocked')),
  created_at timestamptz not null default now(),
  primary key (user_id, friend_user_id)
);

-- Invite tokens
create table invite_tokens (
  token text primary key,
  match_id uuid not null references matches on delete cascade,
  created_by uuid not null references auth.users,
  role_default text not null check (role_default in ('player','viewer')),
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);
```

### Sample Match State JSON
```json
{
  "server": "A",
  "sets_to_win": 2,
  "golden_point": true,
  "score": {
    "sets": [{"A":6,"B":4}, {"A":3,"B":6}],
    "games_current": {"A":5,"B":5},
    "points_current": {"A":"40","B":"40"},
    "tiebreak": false
  }
}
```

## ⚙️ Setup Instructions

### 1. Prerequisites
- Xcode 15.4+
- iOS 17+ / watchOS 10+
- Supabase account
- Apple Developer account (for device testing)

### 2. Clone and Open Project
```bash
cd /Users/daniellindorfer/Builds/padel-counter
open PadelCounter.xcworkspace
```

### 3. Configure Supabase

#### Create Supabase Project
1. Go to [supabase.com](https://supabase.com) and create new project
2. Copy your **Project URL** and **anon/public key**

#### Set up Database Schema
Run this SQL in your Supabase SQL editor:

```sql
-- Enable RLS
alter table auth.users enable row level security;

-- Create profiles table
create table public.profiles (
  user_id uuid references auth.users on delete cascade not null primary key,
  display_name text not null,
  avatar_url text,
  created_at timestamptz default now()
);

-- Create other tables (matches, match_participants, etc.)
-- [Include full SQL schema here]

-- Create Row Level Security policies
create policy "Users can view own profile" 
  on profiles for select using (auth.uid() = user_id);

create policy "Users can update own profile" 
  on profiles for update using (auth.uid() = user_id);

-- [Include all RLS policies]
```

#### Configure App Credentials
1. Open `PadelCounter/Resources/Info.plist`
2. Replace placeholder values:
```xml
<key>SUPABASE_URL</key>
<string>https://YOUR_PROJECT.supabase.co</string>
<key>SUPABASE_ANON_KEY</key>
<string>YOUR_ANON_KEY</string>
```

3. Repeat for `PadelCounterWatch Watch App/Resources/PadelCounterWatch-Watch-App-Info.plist`

### 4. Configure Bundle Identifiers
1. Select **PadelCounter** target → **Signing & Capabilities**
2. Set unique **Bundle Identifier** (e.g., `com.yourname.padelcounter`)
3. Select your **Team**
4. Repeat for **PadelCounterWatch Watch App** target (e.g., `com.yourname.padelcounter.watchkitapp`)

### 5. Build and Run
- Select **PadelCounter** scheme → iPhone device/simulator → **⌘R**
- Select **PadelCounterWatch Watch App** scheme → paired Apple Watch → **⌘R**

## 🔧 Key Features Implementation

### Apple Watch Connectivity
- **WatchConnectivityService** handles bidirectional communication
- Watch sends scoring events to iPhone via `WCSession.sendMessage()`
- iPhone sends match state updates back to Watch
- Haptic feedback on successful point registration

### Event-Sourced Scoring
- All scoring events append to `match_events` table
- Server-side Edge Functions compute authoritative state
- Handles conflict resolution and ensures data consistency
- Supports undo functionality by replaying events

### Real-time Updates
- Supabase Realtime channels broadcast match state changes
- All connected clients (iPhone, Watch, external scoreboard) stay in sync
- Sub-300ms latency for scoring updates

### Deep Links & Invitations
- Universal Links: `https://padelcounter.app/match/invite/{token}`
- Custom URL Scheme: `padelcounter://match/join?token={token}`
- QR codes generated for easy sharing

### Live Activities (Dynamic Island)
- Shows current match score in Lock Screen widget
- Updates automatically via push notifications or app refresh
- Tap to open app and view full match details

## 🎮 User Stories

### Core Flows
1. **Create Match**: Select players, configure rules, start match
2. **Join Match**: Scan QR code or tap invite link, pick team
3. **Live Scoring**: Tap buttons on Watch/iPhone to award points
4. **View Live Score**: External scoreboard shows real-time updates
5. **Match History**: Review past matches, stats, and performance

### Apple Watch Experience
- Prominent **Team A** / **Team B** score buttons
- Current game score display
- Haptic feedback on point scored
- Complications show active match score
- Works offline (queues events for sync)

### External Scoreboard
- Public web page: `https://padelcounter.app/scoreboard/{matchId}`
- Real-time updates via Supabase Realtime
- Perfect for Raspberry Pi in kiosk mode
- QR code sharing from mobile app

## 📈 API Surface (Supabase Edge Functions)

```typescript
// POST /functions/v1/create-match
{
  "rules": {"sets_to_win": 2, "golden_point": true, "tiebreak_to": 7},
  "participants": [
    {"user_id": "...", "team": "A", "role": "player"},
    {"user_id": "...", "team": "B", "role": "player"}
  ]
}

// POST /functions/v1/apply-point  
{
  "match_id": "uuid",
  "team": "A"|"B",
  "source": "watch"|"phone"
}

// POST /functions/v1/undo-point
{
  "match_id": "uuid"
}

// POST /functions/v1/create-invite
{
  "match_id": "uuid", 
  "role_default": "player"|"viewer",
  "expires_in": 86400
}

// POST /functions/v1/accept-invite
{
  "token": "string"
}
```

## 🚀 Development Milestones

### ✅ Phase 0: Project Setup (Completed)
- [x] Xcode workspace with iOS + watchOS targets
- [x] Supabase integration scaffolding  
- [x] Core data models and services
- [x] WatchConnectivity framework setup
- [x] Info.plist configuration for deep links, Live Activities
- [x] Package dependencies (Supabase Swift SDK)

### 🔄 Phase 1: Match Creation & Core UI (Next)
- [ ] Authentication flow (sign up/in)
- [ ] Match creation screens
- [ ] Player selection and team assignment
- [ ] Basic match state management
- [ ] Supabase Edge Functions implementation

### 📅 Phase 2: Apple Watch App
- [ ] Watch UI for live scoring
- [ ] WatchConnectivity message handling
- [ ] Haptic feedback implementation  
- [ ] Watch complications
- [ ] Offline event queuing

### 📅 Phase 3: Real-time Features
- [ ] Supabase Realtime integration
- [ ] Live Activities implementation
- [ ] External scoreboard web page
- [ ] QR code generation and sharing

### 📅 Phase 4: Polish & Release
- [ ] Deep link handling
- [ ] Invite system
- [ ] Match history and statistics
- [ ] App Store submission

## ⚠️ Important Configuration Notes

### Bundle Identifiers
- iOS App: `com.yourname.padelcounter`
- watchOS App: `com.yourname.padelcounter.watchkitapp`
- These must match in both Info.plist files and project settings

### Capabilities Required
- **Associated Domains** (for Universal Links)
- **Background Modes** (for Live Activities and watch sync)
- **WatchConnectivity** framework
- **Live Activities** (iOS 16.1+)

### Environment Variables
Store sensitive keys in:
- Development: Info.plist (for prototyping)
- Production: Keychain or secure configuration management

### Testing
- Use iOS Simulator + watchOS Simulator for basic development
- Requires physical iPhone + Apple Watch for WatchConnectivity testing
- External scoreboard can be tested on any web browser

## 🔒 Security Considerations

- All mutations go through Supabase Edge Functions (server-side validation)
- Row Level Security (RLS) policies protect user data
- Client apps use `anon` key; server functions use `service_role` key
- Rate limiting on Edge Functions prevents spam/abuse
- Invite tokens have expiration times

---

**Next Steps**: 
1. Configure your Supabase credentials in Info.plist files
2. Build and run the iOS app to test basic functionality
3. Start implementing the authentication and match creation flows

The foundation is complete and ready for development! 🎾