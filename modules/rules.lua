-- Share picker
hl.window_rule({
    name = "share-picker",
    match = { class = "hyprland-share-picker" },
    float = true,
    center = true,
    opaque = true,
})

-- PiP
hl.window_rule({
    name = "pip",
    match = { title = ".*Picture[- ]in[- ]Picture.*" },
    float = true,
    pin = true,
    keep_aspect_ratio = true,
})

-- Blur en layers
-- Ojo: ignore_alpha = 1 ignora los pixeles con opacidad <= 1 (o sea, todos).
-- Si el blur no se ve, prueba con 0.5. Lo dejé igual que tu config original.
for _, ns in ipairs({ "waybar", "rofi" }) do
    hl.layer_rule({
        name = "blur-" .. ns,
        match = { namespace = ns },
        blur = true,
        ignore_alpha = 1,
    })
end

-- Opacidad por app ("activa inactiva")
hl.window_rule({ name = "opacity-code", match = { class = "code" }, opacity = "0.92 0.85" })
hl.window_rule({ name = "opacity-zen",  match = { class = "zen" },  opacity = "1.0 1.0" })

-- Permiso para el fade de hyprlock (requiere reiniciar Hyprland, no basta con reload)
hl.permission("/usr/bin/hyprlock", "screencopy", "allow")

-- Ignorar cuando una app pide maximizarse
-- (viene en el config de ejemplo de Hyprland)
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Nemo: flotante, centrado, tamaño de explorador clásico
hl.window_rule({
    name = "nemo",
    match = { class = "^([Nn]emo)$" },
    float = true,
    center = true,
    size = "70% 75%",
})
