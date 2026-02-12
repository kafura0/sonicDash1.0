# ⚡ SONIC DASH 1.0 ⚡

A high-speed infinite runner game inspired by Sonic, built for Roblox.

## 🎮 Current Implementation

### ✅ Core Runner Mechanics
- **Jump & Double Jump** (SPACE) - Vertical movement with air control
- **Slide** (CTRL/C) - Duck under obstacles, faster ground movement
- **Boost** (SHIFT) - Speed burst for 3 seconds
- **Air Dash** (E) - Forward dash while airborne
- **Grinding** - Automatic rail grinding system
- **Stun System** - Visual feedback with spinning stars effect

### 🏙️ City Zone (Starting Area)
- **Radial City Design**: 400-stud radius circular city at the game start
- **Street Grid System**: Interconnected horizontal and vertical streets (60-stud spacing)
- **50-80 Buildings**: Varied heights (20-70 studs), climbable with ladders, interior floors
- **200+ Street Lights**: Warm glow lighting throughout city
- **Shops**: 30% of buildings are shops (Pizza, Cafe, Books, Fashion, Games, etc.)
- **3 Parks**: 50x50 green spaces with trees, benches, and fountains
- **Underground Sewers**: Network of tunnels accessible via manholes, with exit ladder
- **Moving Traffic**: 20 cars driving through streets (25 HP damage hazard)
- **5 Hidden Gold Magnets**: Inside buildings, worth 25 coins each
- **Lane Markings**: Center dashed lines, solid edge lines, crosswalks at all junctions

### 🌍 World System
- **5 Themed Zones**: City, Jungle, Desert, Snow, Cyber
- **Progressive Difficulty**: Each zone increases challenge
- **Speed Multipliers**: 1.0x → 1.2x → 1.4x → 1.6x → 2.0x
- **Coin Multipliers**: 1.0x → 1.5x → 2.0x → 2.5x → 3.0x
- **Unlock Requirements**: Collect coins to unlock next zones (50, 100, 300, 600, 1000)
- **Infinite Loop**: Continuous track with teleport back to start

### 💎 Collectibles & Powerups
- **Coins**: Scattered throughout world, respawn after 5 seconds
- **Magnet Powerup** (Asset ID: 12083372626): Auto-collects 10 nearby coins in 50-stud range
  - Respawns randomly 30-60 seconds after collection
  - Highly visible with glow, beam, and particles
  - Hidden gold magnets in buildings worth 25 coins

### 🚧 Obstacles & Hazards (Difficulty-Scaled)
- **City (Easy)**: Barriers - stun only, every 300 studs
- **Jungle**: Logs - stun, every 250 studs
- **Desert**: Cactus - 10 HP damage, every 200 studs
- **Snow**: Ice Spikes - 15 HP damage, every 150 studs
- **Cyber**: Laser Walls - 20 HP damage, every 120 studs
- **Moving Hazards**: Active on difficulty 3+

### 📊 UI & Progression
- **Main Menu**: Simple "PLAY" button to start
- **HUD**: Coin counter display
- **Zone Detector**: Automatically shows current zone and multipliers
- **Leaderstats**: Coin tracking system
- **Exit Portal**: Requires 50 coins to unlock Jungle zone

### 🎨 Visuals
- **Building Colors**: 6 variations (red brick, blue glass, beige, green, gray, brown)
- **Mahogany Doors**: RGB(100, 60, 40) with Wood material
- **Zone-Colored Roads**: Different colors for each zone
- **Neon Effects**: Glowing coins, lane markings, magnets
- **Dynamic Lighting**: Street lights, car headlights, building windows

## 🚀 Future Ideas & Planned Features

### 🎬 Spawning Systems
- [ ] **Plane Drop-Off**: Player spawns in plane flying over city, then drops/parachutes down to start line
- [ ] **Cinematic Intro**: Camera pan from sky to ground before gameplay starts
- [ ] **Teleport Effects**: Flash/particle effects when respawning or using portals

### 🌴 Additional Zones
- [ ] **Jungle Zone**: Dense vegetation, vine swinging, ancient ruins
- [ ] **Desert Zone**: Sand dunes, quicksand hazards, sandstorms
- [ ] **Snow Zone**: Icy physics, avalanche events, frozen caves
- [ ] **Cyber Zone**: Neon city, holographic obstacles, speed boost tunnels

### 🎮 Enhanced Mechanics
- [ ] **Wall Running**: Run vertically on building sides
- [ ] **Parkour Moves**: Vaulting, climbing, ledge grabbing
- [ ] **Trick System**: Perform tricks in air for bonus points/speed
- [ ] **Combo Meter**: Chain actions for multiplier bonuses

### 💡 World Features
- [ ] **Dynamic Weather**: Rain in jungle, sandstorms in desert, blizzards in snow
- [ ] **Day/Night Cycle**: Time progression with lighting changes
- [ ] **Interactive Objects**: Breakable crates, bounce pads, zip lines
- [ ] **Secret Areas**: Hidden paths with rare collectibles

### 🏆 Competition & Social
- [ ] **Live Leaderboard**: Global/friend rankings for distance/coins/time
- [ ] **Multiplayer Racing**: Race against other players in real-time
- [ ] **Challenges**: Daily/weekly objectives for rewards
- [ ] **Cosmetics**: Unlockable skins, trails, effects

### 🎨 Polish & Effects
- [ ] **Speed Lines**: Visual effect at high speeds
- [ ] **Motion Blur**: Camera blur when boosting
- [ ] **Camera Shake**: Impact feedback for collisions
- [ ] **Particle Trails**: Leave glowing trails behind player
- [ ] **Sound Design**: Music tracks per zone, SFX for all actions

### 🔧 Technical Improvements
- [ ] **Save Data**: Persist coins, unlocks across sessions
- [ ] **Mobile Support**: Touch controls optimization
- [ ] **Performance**: LOD system for distant objects
- [ ] **Anti-Cheat**: Server-side validation

## ⌨️ Controls

- **SPACE**: Jump (press twice for double jump)
- **CTRL / C**: Slide
- **SHIFT**: Boost (3-second speed burst)
- **E**: Air Dash (while airborne)
- **WASD / Arrows**: Movement direction (limited steering while running)

## 🛠️ Tech Stack

- **Rojo**: Professional development workflow (src/ folder syncs to Roblox Studio)
- **Roblox Studio**: Game engine
- **Lua**: Programming language
- **Git**: Version control

## 📁 Project Structure

```
sonicDash1.0/
├── src/
│   ├── client/          # Client-side scripts
│   │   ├── MainMenu.client.lua
│   │   ├── GameHUD.client.lua
│   │   ├── Movement.client.lua
│   │   ├── ZoneDetector.client.lua
│   │   ├── WorldUI.client.lua
│   │   └── MagnetHandler.client.lua
│   ├── server/          # Server-side scripts
│   │   ├── World.server.lua
│   │   ├── StartingArea.server.lua
│   │   ├── CityZoneRadial.server.lua
│   │   ├── CityEnhancements.server.lua
│   │   ├── Leaderstats.server.lua
│   │   ├── WorldManager.server.lua
│   │   ├── Obstacles.server.lua
│   │   ├── MagnetSystem.server.lua
│   │   └── TestMagnet.server.lua
│   └── shared/          # Shared modules
└── default.project.json # Rojo project config
```

## 🚧 Known Issues

- Magnet visibility improvements ongoing (testing on-path placement)
- Need to build remaining zones (Jungle, Desert, Snow, Cyber)
- Portal system between zones not fully implemented

## 📝 Development Notes

### Recent Changes
- ✅ Moved spawn to city entrance (removed warmup road)
- ✅ Built radial city with open exploration
- ✅ Added street lights, shops, parks, sewers
- ✅ Enhanced magnet visibility (size, glow, particles)
- ✅ Added hidden gold magnets in buildings
- ✅ Implemented moving traffic hazards

### Color Palette
- **Roads**: RGB(55, 55, 60) - Dark asphalt
- **Sidewalks**: RGB(160, 160, 165) - Light concrete
- **Doors**: RGB(100, 60, 40) - Mahogany brown
- **Coins**: RGB(255, 215, 0) - Gold
- **Magnets**: RGB(255, 0, 255) - Purple (normal), RGB(255, 215, 0) - Gold (hidden)

---

**Game Start**: Players spawn directly at the city entrance with a checkered start line and "SONIC DASH" banner. The radial city is immediately explorable with streets, buildings, shops, and hidden collectibles. Collect 50 coins to unlock the exit portal to Jungle Zone!
