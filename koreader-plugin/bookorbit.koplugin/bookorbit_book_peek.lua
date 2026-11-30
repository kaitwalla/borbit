-- The quick actions opened by holding a title in the catalog.
local ButtonDialog = require("ui/widget/buttondialog")
local UIManager = require("ui/uimanager")
local _ = require("bookorbit_gettext")

local CatalogUtil = require("bookorbit_catalog_util")

local BookPeek = {}

-- "Books › Standalone": the last two folders of where a download lands.
function BookPeek.folderLabel(path)
    if type(path) ~= "string" or path == "" then return nil end
    local parts = {}
    for part in path:gmatch("[^/]+") do table.insert(parts, part) end
    if #parts == 0 then return "/" end
    return table.concat(parts, " › ", math.max(1, #parts - 1))
end

local function showStatus(catalog, book)
    local dialog
    local buttons = {}
    local current = book.readStatus
    for i, status in ipairs(CatalogUtil.SETTABLE_READ_STATUSES) do
        local row = math.ceil(i / 2)
        buttons[row] = buttons[row] or {}
        table.insert(buttons[row], {
            text = status.text .. (status.id == current and " *" or ""),
            callback = function()
                UIManager:close(dialog)
                catalog:applyReadStatus(book, status.id)
            end,
        })
    end
    dialog = ButtonDialog:new{ title = _("Set status"), buttons = buttons }
    UIManager:show(dialog)
end

function BookPeek.open(catalog, book, cached)
    catalog:refreshOnDevice()
    local path = catalog:detailReadPath(cached or book)
    local dialog
    dialog = ButtonDialog:new{
        title = book.title or _("Untitled"),
        buttons = {
            {
                {
                    text = _("Set status"),
                    callback = function()
                        UIManager:close(dialog)
                        showStatus(catalog, book)
                    end,
                },
            },
            {
                {
                    text = path and _("Remove download") or _("Download"),
                    callback = function()
                        UIManager:close(dialog)
                        if path then
                            catalog:removeCatalogFile(path)
                        else
                            catalog:downloadBookFromCatalog(book)
                        end
                    end,
                },
            },
        },
    }
    UIManager:show(dialog)
end

return BookPeek
