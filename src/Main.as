// Quick Skin Changer — pick a vehicle skin from a dropdown in the Openplanet
// "Plugins" menu and apply it. The swap becomes visible at the game's next
// skin reload: opening/closing the pause menu (ESC) or a map change.

#if TMNEXT

GameInfo@ gi = GameInfo();

bool loading = false;
bool busy = false;
bool firstLoad = true;

array<Skin@> favoriteSkins;
array<Skin@> prestigeSkins;

Skin@ lastApplied;      // last skin applied by this plugin (may be stale if changed in the garage)
bool usingPrestige = false;

void Main() {
}

void RenderMenu() {
    if (firstLoad && !loading) {
        firstLoad = false;
        startnew(LoadSkinsCoroutine);
    }

    if (!UI::BeginMenu(Icons::Car + " Quick Skin Changer")) {
        return;
    }

    if (loading) {
        UI::MenuItem("Loading skins...", "", false, false);
        UI::EndMenu();
        return;
    }

    if (busy) {
        UI::MenuItem("Applying skin...", "", false, false);
        UI::EndMenu();
        return;
    }

    if (UI::MenuItem("Reload skins")) {
        startnew(LoadSkinsCoroutine);
    }
    if (UI::MenuItem("Reset to default")) {
        startnew(ResetToDefaultCoroutine);
    }

    if (!Permissions::UseCustomSkin()) {
        UI::Separator();
        UI::MenuItem("\\$f80No Club access: custom skins unavailable\\$z", "", false, false);
    }

    RenderSkinMenuSection("Favorites", favoriteSkins, false);
    RenderSkinMenuSection("Prestiges", prestigeSkins, true);

    UI::EndMenu();
}

void RenderSkinMenuSection(const string &in title, array<Skin@>@ skins, bool prestige) {
    UI::Separator();
    UI::Text("\\$aaa" + title + "\\$z");
    for (uint i = 0; i < skins.Length; i++) {
        auto skin = skins[i];
        bool isCurrent = lastApplied !is null && skin.Id == lastApplied.Id
            && (prestige == usingPrestige);
        if (UI::MenuItem(skin.DisplayName(), "", isCurrent, true)) {
            @lastApplied = skin;
            usingPrestige = prestige;
            startnew(ApplySkinCoroutine, skin);
        }
    }
    if (skins.Length == 0) {
        UI::MenuItem("(none found — use Reload skins)", "", false, false);
    }
}

// ------------------------------------------------------------- coroutines

void LoadSkinsCoroutine() {
    loading = true;
    favoriteSkins.RemoveRange(0, favoriteSkins.Length);
    prestigeSkins.RemoveRange(0, prestigeSkins.Length);

    if (gi.DataFileMgr !is null) {
        if (Permissions::UseCustomSkin()) {
            LoadFavoriteSkins(gi, favoriteSkins);
        }
        LoadPrestigeSkins(gi, prestigeSkins);
    }

    loading = false;
}

void ApplySkinCoroutine(ref@ skinRef) {
    auto skin = cast<Skin@>(skinRef);
    if (skin is null) return;
    busy = true;

    bool ok = false;
    if (skin.SkinType == "CustomSkin") {
        ok = EquipFavoriteSkin(gi, cast<FavoriteSkin@>(skin));
    } else if (skin.SkinType == "Prestige") {
        ok = EquipPrestigeSkin(gi, cast<PrestigeSkin@>(skin));
    }

    if (ok) {
        UI::ShowNotification("Quick Skin Changer",
            "Skin set to: " + skin.DisplayName()
            + "\nVisible the next time you load into a map.", 5000);
    } else {
        UI::ShowNotification("Quick Skin Changer", "Failed to set skin: " + skin.DisplayName(), 5000);
    }

    busy = false;
}

void ResetToDefaultCoroutine() {
    busy = true;
    ResetPrestige(gi);

    auto dataFileMgr = gi.DataFileMgr;
    if (dataFileMgr !is null) {
        MwId userId = gi.UserId;
        // Unset returns the generic task result, not the typed skin one.
        CWebServicesTaskResult@ req =
            dataFileMgr.AccountSkin_NadeoServices_Unset(userId, "Models/CarSport");
        while (req.IsProcessing) {
            yield();
        }
        bool cleared = req.HasSucceeded;
        if (req.HasFailed) {
            error("QuickSkinChanger: unsetting skin failed: "
                + req.ErrorType + " | " + req.ErrorCode + " | " + req.ErrorDescription);
        }
        dataFileMgr.TaskResult_Release(req.Id);

        if (cleared) {
            UI::ShowNotification("Quick Skin Changer",
                "Skin cleared — back to default."
                + "\nVisible the next time you load into a map.", 5000);
        }
    }

    @lastApplied = null;
    usingPrestige = false;
    busy = false;
}

#endif
