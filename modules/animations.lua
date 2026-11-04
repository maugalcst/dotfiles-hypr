hl.config({
    animations = {
        enabled = true,
    },
})

-- Antes: bezier = smooth, 0.25, 1.0, 0.5, 1.0
hl.curve("smooth", { type = "bezier", points = { { 0.25, 1.0 }, { 0.5, 1.0 } } })

-- Antes: animation = NOMBRE, ON/OFF, VELOCIDAD, CURVA, ESTILO
hl.animation({ leaf = "windows",     enabled = true, speed = 4, bezier = "smooth", style = "popin 80%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3, bezier = "smooth", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "smooth" })
hl.animation({ leaf = "fade",        enabled = true, speed = 4, bezier = "smooth" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 4, bezier = "smooth", style = "slidefade 20%" })
