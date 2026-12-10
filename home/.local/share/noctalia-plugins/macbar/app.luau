--!nonstrict
-- Nome do app em foco. O ~/.local/bin/appname-watch empurra com
--   noctalia msg plugin arthurhmarinho/macbar:app all set '<nome>'
-- e, ao carregar, o widget pede uma vez (appname-watch --once) para nao
-- ficar vazio ate a proxima troca de foco.

local name = ""

-- Negrito, como o nome do app na barra do Mac. Plugin nao recebe font_weight do
-- [widget.*] (o config responde "unknown setting"), entao o peso vai pela UI
-- declarativa quando a API tem; senao cai no setText com o peso da barra.
local declarativo = type(barWidget.render) == "function" and type(ui) == "table" and type(ui.label) == "function"

local function render()
  if declarativo then
    local ok = pcall(barWidget.render, ui.label({ text = name, fontWeight = "bold" }))
    if not ok then
      declarativo = false
    end
  end
  if not declarativo then
    barWidget.setText(name)
  end
  barWidget.setVisible(name ~= "")
end

local function refresh()
  noctalia.runAsync(noctalia.expandPath("~/.local/bin/appname-watch") .. " --once", function(result)
    if type(result) == "table" and not result.timedOut and result.exitCode == 0 then
      name = string.gsub(result.stdout or "", "%s+$", "")
      render()
    end
  end, 3000)
end

function update()
  noctalia.setUpdateInterval(600000)
  refresh()
end

function onIpc(event, payload)
  if event == "set" then
    name = payload or ""
    render()
  end
end

render()
