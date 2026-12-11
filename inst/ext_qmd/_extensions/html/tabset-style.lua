-- Reads the YAML key tabset-colour and writes it into the page header as the
-- CSS custom property --tabset-colour. Quarto drops extra classes on tabset
-- Divs, so a class-based approach does not work. The rules that use the
-- colour live in _extensions/html/styles.css, which falls back to midnightblue.
local hex = {
  midnightblue = "#1F3B73",
  azureblue = "#426EA8",
  teal = "#00A39C",
  saffron = "#F1B434",
  pumpkin = "#F56B00",
  celestialblue = "#4A99DE"
}

function Meta(meta)
  local colour = "midnightblue"
  if meta["tabset-colour"] ~= nil then
    local c = pandoc.utils.stringify(meta["tabset-colour"]):lower()
    if hex[c] then
      colour = c
    else
      io.stderr:write("tabset-style.lua: unknown tabset-colour '" .. c .. "'; using midnightblue\n")
    end
  end
  quarto.doc.include_text("in-header",
    "<style>:root { --tabset-colour: " .. hex[colour] .. "; }</style>")
  return meta
end
