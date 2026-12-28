Config = Config or {}

---@type boolean
Config.Debug = false

---@type 'auto' | 'qbx_core' | 'qb-core' | 'es_extended'
Config.Framework = 'auto'

---@type 'auto' | 'ox_inventory' | 'one_inventory' | 'qb-inventory' | 'qs-inventory' | 'codem-inventory' | 'core_inventory' | 'origen_inventory' | 'tgiann-inventory' | 'ps-inventory' | 'jpr-inventory' | 'jaksam_inventory' | 'm-Inventory' | 'qb-framework' | 'esx-framework'
Config.Inventory = 'auto'

---@type 'auto' | 'ox_target' | 'qb-target' | 'tgiann-target' | 'core_focus' | 'sleepless_interact'
Config.Target = 'auto'

---@type 'auto' | 'internal' | 'midnight_ui' | 'lation_ui' | 'ox_lib' | 'vms_notifyv2' | 'codem-notification' | 'brutal_notify' | 'fl-notify' | 'mythic_notify' | 'okokNotify' | 'pnotify' | 'solaire_notify' | 't-notify' | 'wasabi_notify' | 'zsx_uiv2' | 'r_notify'
Config.Notify = 'auto'

---@type 'auto' | 'midnight_ui' | 'ox_lib' | 'lation_ui' | 'qb-input'
Config.Inputs = 'auto'

---@type 'auto' | 'midnight_ui' | 'ox_lib' | 'lation_ui' | 'okokTextUI' | 'cd_drawtextui' | 'jg-textui' | 'lab-TextUI' | 'lab-HintUI' | 'zsx_uiv2'
Config.TextUI = 'auto'

---@type 'auto' | 'midnight_ui' | 'ox_lib' | 'lation_ui' | 'qb-menu'
Config.Menu = 'auto'

---@type 'auto' | 'midnight_ui' | 'ox_lib' | 'lation_ui' | 'wasabi_uikit' | 'progressbar' | 'zsx_uiv2'
Config.Progress = 'auto'

---@type 'auto' | 'none' | 'midnight_ui'
Config.UI = 'auto'

---@type 'auto' | 'internal' | 'kartik-mdt' | 'ps-dispatch' | 'cd_dispatch' | 'tk_dispatch' | 'rcore_dispatch' | 'lb-tablet' | 'origen_police' | 'core_dispatch' | 'codem-dispatch' | 'wasabi_mdt' | 'redutzu-mdt' | 'qs_dispatch' | 'piotreq_gpt' | 'linden_outlawalert' | 'fd_dispatch' | 'emergencydispatch' | 'bub-mdt'
Config.Dispatch = 'auto'

---@type 'auto' | 'internal' | 'midnight_banking' | 'qb-banking' | 'okokBanking' | 'renewed-banking' | 'wasabi_banking' | 'kartik-banking' | 'fd_banking' | 'dhs-banking' | 'tgg-banking' | 'tgiann-bank'
Config.Banking = 'auto'
