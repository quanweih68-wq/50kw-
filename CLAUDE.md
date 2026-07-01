# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

储能管理系统 (Energy Storage Management System) - Qt 6 C++ application for monitoring and controlling energy storage devices via Modbus TCP/RTU, RS232, and custom serial server protocols.

## Build Commands

```bash
# Build with qmake (Qt Creator default)
qmake stored_energy.pro
mingw32-make  # or make on Linux

# Build with tests enabled (Qt Test framework)
qmake CONFIG+=test stored_energy.pro
mingw32-make

# Run application
./stored_energy.exe

# Run with fullscreen/maximized mode
./stored_energy.exe --fullscreen
./stored_energy.exe --maximized
```

Qt Creator build directory: `build/Desktop_Qt_6_9_3_MinGW_64_bit-Debug/`
Qt version: 6.9.3, MinGW 64-bit. Preferred build method is via Qt Creator (Ctrl+R) rather than command-line qmake.

## Running Tests

```bash
# Python tests — independent protocol/algorithm validation (no Qt dependency)
cd tests/python_tests
# Test 1: CRC16, FrameCodec encode/decode, QPIRI/QPIGS parsing, Custom protocol parsing, auto-detect, full data flow integration (~520 lines)
pytest test_architecture.py -v
# Test 2: Voltage regulation decision logic (4-priority), cooldown, battery SOC gates, GPMP/MCHGC step math, deadband, mode-switch FSM (16 grid-connect / 8 off-grid), unbalance calculation, config defaults (~560 lines)
pytest test_voltage_regulation.py -v

# Serial Port API tests (standalone CMake build)
cd src/serial_port_api
cmake -B build
cmake --build build --config Release
cd build && ctest -V

# Qt Test (C++ unit tests — placeholder, no real tests yet)
qmake CONFIG+=test stored_energy.pro && mingw32-make
```

## Architecture

### Data Flow

```
TCP/Serial Data → ProtocolRouter (frame detection/decoding)
                       ↓
              DataParserManager → IDataParser (PCS/Custom/Modbus)
                       ↓
              DataEventBus (publish/subscribe)
                       ↓
              DataManager → UI (DataChangeEvent subscription)
                       ↓
              CommandBus ←── UI/VoltageRegulationController
                       ↓
              ICommandHandler → CommunicationManager → Device
```

### Core Managers (Singletons, initialized in order)

1. **Logger** - Logging system with file rotation and level filtering
2. **ConfigManager** - Loads `config.json` at startup
3. **DatabaseManager** - SQLite database. Path: `${AppData}/stored_energy.db`
4. **CommunicationManager** - Manages communication channels, priority routing, failover
5. **CommandBus** - Unified command dispatch, routes to protocol handlers. Supports `executeByClientId()` for MAC-addressed PCS commands
6. **DeviceManager** - Device lifecycle, polling, state monitoring. Uses `IDeviceAdapter` pattern
7. **DataManager** - Data point subscriptions, validation, alarm checking. Subscribes to `DataEventBus`
8. **DebugManager** - Global debug toggle per module (communication/device/UI/data/db/system/algorithm), simulated data generation
9. **UserManager** - User authentication, role-based access (`login()`, `isAdmin()`)
10. **ProtocolRouter** (singleton) - Receives raw data, detects protocol via `FrameCodec`, routes to correct `IDataParser`
11. **DataParserManager** (singleton) - Registry of `IDataParser` instances, supports auto-detection
12. **DataEventBus** (singleton, in `src/core/`) - Publish/subscribe for device data distribution

### New Communication Layer (post-refactor)

The protocol handling chain has been decomposed into three layers:

| Layer | Interface | Responsibilities |
|-------|-----------|-----------------|
| **Transport** | `ITransport` | Raw connection, send/receive bytes. `TcpServerTransport` is the TCP implementation |
| **Frame Codec** | `FrameCodec` | Frame boundary detection (`findFrame()`), encode/decode, CRC/checksum validation. Configurable via `FrameConfig` (header, footer, address offset, checksum type) |
| **Data Parser** | `IDataParser` | Semantic parsing of decoded payload → data fields. `PcsDataParser`, `ModbusDataParser`, `CustomDataParser` |

`ProtocolRouter` orchestrates all three: receives raw data from transport → uses `FrameCodec` to find/decode frames → uses `DataParserManager` to parse payload → publishes to `DataEventBus`.

### Device Layer

- `AbstractPollingFactory` — base class for adapter factories with polling timers, heartbeat checks, and automation tasks (PeriodicPolling, HeartbeatCheck, AlarmCheck, ScheduledTask). Source: `src/device/abstractpollingfactory.cpp` (no matching .h; header is inline in the .cpp)
- `PCSAdapterFactory` — creates PCS device adapters, provides `sendPCSCommand()` static method
- `CustomAdapterFactory` — creates Custom protocol device adapters
- `IDeviceAdapter` — device communication abstraction (`ModbusDeviceAdapter`, `PcsDeviceAdapter`, `CustomDeviceAdapter`)

### Module Structure

- `src/core/` — ConfigManager, DataManager, DatabaseManager, Logger, ErrorHandler, CommandBus, DataEventBus, UserManager, DebugManager, VoltageRegulationController
  - `icommandhandler.h` — Protocol handler interface
  - `pcscommandhandler.h/cpp`, `customcommandhandler.h/cpp`, `modbuscommandhandler.h/cpp`
- `src/communication/` — CommunicationManager, AbstractCommunication, FrameCodec, FrameConfig, ProtocolRouter, ModbusUtils
  - `protocols/` — ModbusTcpClient, ModbusRtuClient, Rs232SerialPort, SerialServerClient, SerialServerServer, IProtoHandler, PcsProtoHandler, CustomProtoHandler
  - `dataparser/` — IDataParser, DataParserManager, PcsDataParser, ModbusDataParser, CustomDataParser
  - `transport/` — ITransport, TcpServerTransport
- `src/device/` — DeviceManager, IDeviceAdapter, AbstractPollingFactory, adapter factories
- `src/ui/` — MainWindow, Sidebar, StatusBar, pages/cards/dialogs, ThemeManager, DesignTokens
- `src/algorithms/` — VoltageQualityAlgorithm (GB/T 12325-2008)
- `src/serial_port_api/` — Standalone TCP serial server library (CMake, compiled directly into main project via `.pro`). Uses `third_party/json.hpp` (nlohmann single-header JSON). Tests use Google Test.

### Algorithms Module

`src/algorithms/` — **VoltageQualityAlgorithm** (GB/T 12325-2008) with two core algorithms:

| Algorithm | Method | Description |
|-----------|--------|-------------|
| 三相不平衡度优化 | `optimizeUnbalance()` | Reduces unbalance degree by 3%. Method 1: relative (×0.97), Method 2: absolute (−3pp). Computes optimized three-phase voltages. |
| 电压合格率提升 | `optimizeQualificationRate()` | Raises qualification rate by 2pp. Calculates additional qualified duration needed. |

Key data structures: `ThreePhaseVoltage`, `VoltageUnbalanceResult`, `VoltageQualificationResult`, `VoltageOptimizationResult`, `QualificationOptimizationResult`.

### Shutdown Order (reverse of initialization)

1. DeviceManager::stopPolling()
2. DataManager::shutdown()
3. DeviceManager::shutdown()
4. CommunicationManager::shutdown()
5. DatabaseManager::closeDatabase()
6. Logger::shutdown()

## UI Architecture

### Navigation (PageIndex enum in `uitypes.h`)

```
DeviceDetection = 0  // 台区用电检测 — main monitoring page
RealTimeData   = 1  // 实时数据 — PCS voltage/power/battery/temp charts
HistoryData    = 2  // 历史数据 — 4 tabs (device data, PCS data, alarms, boost data)
Settings       = 3  // 设置
MetaData       = 4  // 元数据采集 — collector voltage/current charts + collapsible panels
```

Navigation is via `Sidebar` (vertical left panel) with system overview metrics, nav buttons, and emergency controls. `MainWindow` uses `QStackedWidget` for page switching.

### Key UI Components

- **Sidebar** — Left navigation panel with system overview, page buttons, power toggle, emergency stop
- **StatusBar** — Top status bar
- **DeviceDetectionCard** — Main monitoring card with collector slide pages, PCS GridSeq state machine (16-step grid-connect / 8-step off-grid), user role-based control visibility
- **RealTimeDataPage** — Dual-column layout: left = power/capacity area charts, right = voltage/temperature line charts
- **HistoryDataPage** — 4 tabs with date-range filter (uses `DatePicker` + `CalendarPopup`)
- **MetaDataPage** — Boost voltage charts + collapsible collector info panels (`CollectorInfoPanel`)
- **SettingsPage** — Communication settings, device config, voltage regulation settings
- **LoginDialog** — Username/password auth, emitted `loginRequested` signal, lazy-loaded
- **PcsParameterDialog** — Multi-tab PCS parameter viewer/editor (rated params, charging, battery, grid, power, enable functions, time periods, auto-regulation tab with `SlideToggle`)
- **CollapsiblePanel** — Animated expand/collapse with lazy content builder
- **CollectorInfoPanel** — Grid layout displaying three-phase collector field rows
- **CardWidget** — Reusable elevated/outlined card frame with hover shadow animation
- **MetricItem** — Label + value + unit display, three sizes (Large/Normal/Compact). `DataRow` pairs two `MetricItem`s
- **SlideToggle** — Custom-painted toggle switch (60×30px) with color animation, fully inline in header
- **CommandRequestHandler** — Encapsulates 20+ PCS P16 remote control commands, dispatches via `CommandBus::executeByClientId()`
- **CommandResponseHandler** — Subscribes to `CommandBus::subscribeAll`, parses raw responses, emits `responseParsed` signal

已废弃组件（不在 PageIndex 中）：demandresponsecard, powerqualitycard, datatrendpage, navigationbar

### Design System (`designtokens.h` + `ThemeManager`)

- Design tokens: colors (light/dark themes, brand, semantic, chart), spacing (4px grid), border radius, typography, shadows, layout (container widths, breakpoints, sidebar width, header height), animation, z-index
- `ThemeManager` supports responsive breakpoints: DesktopLarge (≥1280), DesktopSmall (≥1024), Tablet (≥768), Mobile (<768)
- Layout spacing, margins, font sizes adapt to window width

### SVG Resources (`resources.qrc`, `/svg/` prefix)

14 SVG icons loaded as aliases: fullscreen, shrink, user, nav_overview, nav_detection, nav_realtime, nav_history, nav_settings, nav_energy, nav_metadata, arrow_right, arrow_down, emergency_stop, warning_sign.

## Key Architectural Patterns

### Bridge Pattern: Voltage Regulation
`VoltageRegulationController` (per-phase) communicates with `DeviceDetectionCard` via signals: `modeSwitchRequested` / `onExternalModeSwitchResult`. The controller decides `RegulationAction` (Idle/Boost/PullDown/Waiting/Switching/Adjusting) based on voltage readings, SOC limits, and mode cooldown.

### Voltage Regulation Data Sources（双源馈送）

电压调节控制器有两路数据输入：

| 数据 | 来源 | 条件 | 说明 |
|------|------|------|------|
| 电压 | 采集器1 (deviceId=3) | collectorCount > 0 | 采集器电压是电网连接点测量，精度更高，优先使用 |
| 电压 | PCS gridVoltage (deviceId=1) | collectorCount == 0 | 无采集器时，用 PCS 内部电压测量作为替代 |
| 电池SOC | PCS (deviceId=1) | 始终 | 每次 PCS 响应时推送，不需要采集器 |

`MainWindow::processPcsPhaseResponse()` 在 deviceId==1 时：
- 推送 batteryCapacity 到所有 3 个控制器
- collectorCount==0 时，额外推送本相 gridVoltage 到对应控制器

`MainWindow::onDataChanged()` 在 deviceId==FIRST_COLLECTOR_DEVICE_ID 且 collectorCount>0 时：
- 推送采集器 voltageA/B/C 到对应控制器
- 计算三相不平衡度 + 合格率

采集器电压和 PCS 电压不会同时喂入同一控制器（通过 collectorCount 条件互斥）。

### MAC Addressing for PCS
PCS devices are addressed by MAC address (configured in `config.json` `ui.pcsMacAddresses`). `MainWindow` maintains `m_pcsMacToPhase` mapping. `CommandBus::executeByClientId()` uses client MAC string.

### Watchdog System
- PCS watchdogs per MAC address, external station watchdogs per deviceId
- 10-second timeout (`WATCHDOG_TIMEOUT_MS`). Offline detection updates sidebar online count.

### Grid-Connect/Off-Grid State Machine
`DeviceDetectionCard` drives PCS grid-connect (16-step) and off-grid (8-step) sequences via PCS protocol commands.

### User Role Control
`UserManager` supports `login()`/`logout()` with hashed passwords. UI applies `applyRoleBasedAccess()` to show/hide controls based on admin/user role.

## Protocol System

### Device Protocols (config.json `protocol` field)

| Value | Handler | Frame Format |
|-------|---------|--------------|
| `PCS_P16` | PcsCommandHandler | Voltronic ASCII (QPIGS/QPIRI) |
| `Custom` | CustomCommandHandler | `AA BB + addr + func + data + CRC16 + 55` |
| `modbus_tcp` / `modbus_rtu` | ModbusCommandHandler | Standard Modbus frames |
| `auto` | Auto-detect by frame characteristics | - |

### CommandBus Usage

```cpp
// Execute command with callback
CommandBus::instance()->execute(deviceId, "remoteTurnOn", {},
    [](const CommandEvent& event) {
        if (event.state == CommandState::Completed) { /* success */ }
    }, 3000);

// MAC-addressed PCS command (used by CommandRequestHandler)
CommandBus::instance()->executeByClientId(macAddr, "remoteTurnOn", {});

// PCS commands: remoteTurnOn, remoteTurnOff, setChargingCurrent, etc.
// Custom commands: readRegister, writeRegister, reset, start, stop
// Modbus commands: readHoldingRegister, writeSingleRegister, etc.
```

See `docs/commandbus_guide.md` for full command list.

## Configuration

`config.json` contains:
- Application settings (theme, update interval, data save interval)
- Database settings (SQLite path, backup, max records)
- Communication settings (Modbus TCP/RTU, RS232, SerialServer client/server with `portProtocolMapping`)
- Factory polling configs (intervals, heartbeat, automation tasks)
- Device definitions with `dataMerge` for multi-protocol field mapping and `registers` for register definitions
- UI config (`pcsMacAddresses`, `collectorCount`)。collectorCount 可以为 0（纯逆变器场景），此时采集器 UI 区域隐藏，电压调节、不平衡度、合格率改用 PCS 数据
- Alarm thresholds (voltage, current, temperature, frequency)
- Logging configuration
- Voltage regulation parameters (deadband, qualification range, unbalance threshold, GPMP/MCHGC step ratios, battery SOC limits, mode switch cooldown)

See `docs/config_guide.md` for complete reference.

## Adding New Variables

1. Add register definition in `config.json` under `devices[].registers`
2. Optionally register data point in `DataManager::initializeDataPoints()`
3. Add field mapping in `DataManager::onDeviceDataUpdated()` if needed

See `docs/add_variable_guide.md` for detailed steps.

## Related Documentation

| File | Content |
|------|---------|
| `docs/config_guide.md` | config.json configuration reference |
| `docs/commandbus_guide.md` | CommandBus usage and protocol commands |
| `docs/add_variable_guide.md` | Adding new data variables |
| `docs/factory_polling_guide.md` | Factory polling and automation tasks |
| `docs/技术文档.md` | Full technical documentation (Chinese) |
| `docs/快速入门.md` | Quick start guide |
| `docs/使用说明.md` | User manual |
| `docs/基本协议.md` | Protocol documentation |
| `docs/台区储能系统上位机方案.md` | System design document |
| `docs/responsive_design_spec.md` | Responsive design specification |
| `docs/开发工作记录.md` | Development work log |
| `docs/项目添加需求.md` | Feature requirement additions |
| `config_example.json` | Example config for reference |
| `.claude/plan_agent1_design.md` | Voltage qualification & imbalance fix design |
| `.claude/plan_agent2_review.md` | Code review findings (dead code, data flow bugs, pointer bugs, division-by-zero) |

## Qt Dependencies

Modules: `core gui sql charts serialport serialbus network svg`
C++ standard: C++17
Windows: Links `ws2_32` for socket operations
