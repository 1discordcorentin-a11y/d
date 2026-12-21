-- oink.industries
-- lua source: addons/classicbox_ui/lua/classicbox_ui/cb_html.lua
local PANEL={}

function PANEL:OnDocumentReady()
self:AddFunction("gmod","openurl",gui.OpenURL)
self:RunJavascript(
[[document.addEventListener("click", function (event) {
		const link = event.target.closest("a");
		if (!link) return;

		const href = link.getAttribute("href");
		if (!href || href.startsWith("#") || href.startsWith("javascript:")) return;

		try {
			const url = new URL(href, location.href);
			if (url.origin === location.origin) return;
		} catch {
			return;
		}

		if (typeof gmod !== "undefined" && typeof gmod.openurl === "function") {
			event.preventDefault();
			gmod.openurl(link.href);
		}
	});
	]])
end

vgui.Register("CBHTML",PANEL,"DHTML")
