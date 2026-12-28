## midnight_bridge

A standalone compatibility bridge for midnight studio resources, the community is more then welcome to add any additions needed for there own use as a pr if it makes sense to the project, although this will be staying minimal for midnight studios own use so would rather you create your own fork if necessary

## Documentation

- [docs](https://midnightstudios-store.gitbook.io/midnight-studios/midnight_bridge)

## support

- [discord](https://discord.gg/8YpYsafebn)

## Features

- One `Bridge` API for client and server scripts
- Support for Qbox, QBCore and ESX

## Requirements

- [ox_lib](https://github.com/overextended/ox_lib)
- [oxmysql](https://github.com/overextended/oxmysql)
- A supported framework: `qbx_core`, `qb-core` or `es_extended`

## Installation

1. Place `midnight_bridge` in your server's `resources` folder.
2. Start it after your framework, inventory and UI resources, and before any script that uses it:

```cfg
ensure ox_lib
ensure oxmysql

# framework, inventory, target and UI resources

ensure midnight_bridge

# scripts that use midnight_bridge
```

The server console lists the provider selected for each module on startup.

## Supported resources

| Module | Providers |
|---|---|
| Framework | `qbx_core`, `qb-core`, `es_extended` |
| Inventory | `ox_inventory`, `one_inventory`, `qb-inventory`, `qs-inventory`, `ps-inventory`, `jpr-inventory`, `codem-inventory`, `core_inventory`, `origen_inventory`, `tgiann-inventory`, `jaksam_inventory`, `m-Inventory` |
| Target | `ox_target`, `qb-target`, `tgiann-target`, `core_focus`, `sleepless_interact` |
| Notify | `midnight_ui`, `ox_lib`, `lation_ui`, `okokNotify`, `mythic_notify`, `brutal_notify`, `codem-notification`, `fl-notify`, `pnotify`, `r_notify`, `solaire_notify`, `t-notify`, `vms_notifyv2`, `wasabi_notify`, `zsx_uiv2` |
| TextUI | `midnight_ui`, `ox_lib`, `lation_ui`, `okokTextUI`, `cd_drawtextui`, `jg-textui`, `lab-TextUI`, `lab-HintUI`, `zsx_uiv2` |
| Inputs | `midnight_ui`, `ox_lib`, `lation_ui`, `qb-input` |
| Menu | `midnight_ui`, `ox_lib`, `lation_ui`, `qb-menu` |
| Progress | `midnight_ui`, `ox_lib`, `lation_ui`, `wasabi_uikit`, `progressbar`, `zsx_uiv2` |
| UI | `midnight_ui` |
| Dispatch | `kartik-mdt`, `ps-dispatch`, `cd_dispatch`, `tk_dispatch`, `rcore_dispatch`, `lb-tablet`, `origen_police`, `core_dispatch`, `codem-dispatch`, `wasabi_mdt`, `redutzu-mdt`, `qs_dispatch`, `piotreq_gpt`, `linden_outlawalert`, `fd_dispatch`, `emergencydispatch`, `bub-mdt` |
| Banking | `midnight_banking`, `qb-banking`, `okokBanking`, `renewed-banking`, `wasabi_banking`, `kartik-banking`, `fd_banking`, `dhs-banking`, `tgg-banking`, `tgiann-bank` |
| Callback | ox_lib (`Bridge.Callback.Register` / `Trigger` / `Await`) |

Framework adapters fire `midnight_bridge:server:playerLoaded` when a character finishes loading. `Bridge.Input` aliases `Bridge.Inputs`, and `Bridge.Language.Locale` aliases `Bridge.Locale`. Inventory `AddItem` / `RemoveItem` accept either midnight order `(inv, item, count, metadata, slot)` or community order `(inv, item, count, slot, metadata)`.

Notify, Dispatch and Banking also have an `internal` fallback. The banking fallback holds no accounts: balances read as `0`, and deposits and withdrawals return `false`.

For servers using the framework's built-in inventory, set `Config.Inventory` to `'qb-framework'` or `'esx-framework'`. These are never selected automatically.

## Usage

Add the import and dependency to your resource's `fxmanifest.lua`:

```lua
shared_scripts {
    '@ox_lib/init.lua',
    '@midnight_bridge/import.lua',
}

dependencies {
    'midnight_bridge',
}
```

The global `Bridge` table is then available in your client and server scripts. For example, on the server:

```lua
if Bridge.Inventory.AddItem(source, 'water', 1) then
    Bridge.Notify.Send(source, {
        description = 'You received a bottle of water.',
        type = 'success',
    })
end
```

Input, menu, progress and skill check results come from the client. Always validate them on the server!

## License

`midnight_bridge` is licensed under the **GNU General Public License v3.0** (`GPL-3.0-only`). See [LICENSE](LICENSE) for the full text.

You may use, modify and redistribute this resource under those terms. If you distribute it, modified or not, you must keep the license and copyright notices and make the complete source code available under the same license.

This program is distributed WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

## Credits

### Special thanks

A huge thank you to [MrNewb](https://github.com/MrNewb) and [Newb_Bridge](https://github.com/MrNewb/Newb_Bridge). Portions of `midnight_bridge` are based on Newb_Bridge, which is licensed under GPL-3.0-only. They were modified by Midnight Studios in December 2026. If you find this resource useful, please check out and support the original project.

### Other authors

Newb_Bridge builds on the work of other developers, who deserve credit here too:

| Project | Author | Credited for | License |
|---|---|---|---|
| [ox_lib](https://github.com/overextended/ox_lib) | Copyright (C) 2021 [Linden](https://github.com/thelindat) | The lazy-loading pattern behind `import.lua` | [LGPL-3.0-or-later](LICENSES/LGPL-3.0.txt) |
| [Renewed-Lib](https://github.com/Renewed-Scripts/Renewed-Lib) | Renewed Scripts (FjamZoo et al.) | Job count and player snapshot concepts | GPL-3.0 |
| [Community Bridge](https://github.com/The-Order-of-the-Sacred-Framework/community_bridge) | The Order of the Sacred Framework | Bridge concepts and provider coverage | GPL-3.0 |

The full list of Newb_Bridge's sources is in its [ATTRIBUTIONS.md](https://github.com/MrNewb/Newb_Bridge/blob/main/ATTRIBUTIONS.md).

`midnight_bridge` is maintained separately, so please report any issues with it to Midnight Studios rather than to the authors above.
