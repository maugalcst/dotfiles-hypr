-- Layout físico: monitor externo ARRIBA, laptop ABAJO
--
--   ┌──────────────────────┐
--   │   HDMI-A-1 (1920)    │  y = -1080
--   └──────────────────────┘
--       ┌──────────────┐
--       │  eDP-1 (1440)│      y = 0
--       └──────────────┘
--
-- x=-240 centra el HDMI (1920) sobre el eDP (1440 lógicos)

hl.monitor({ output = "eDP-1",    mode = "2880x1920@120", position = "0x0",       scale = 2 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@144", position = "-240x-1080", scale = 1 })
hl.monitor({ output = "",         mode = "preferred",     position = "auto",      scale = 1 })
