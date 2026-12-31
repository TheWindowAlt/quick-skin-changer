class Skin {
    string Id;
    string Name;
    string SkinType;

    string DisplayName() const {
        return Name.Length > 0 ? Name : Id;
    }
}

class FavoriteSkin : Skin {
    string FileName;
    string CreatorDisplayName;

    FavoriteSkin() {}

    FavoriteSkin(CNadeoServicesSkin@ data) {
        Id = data.Id;
        Name = data.DisplayName.Length > 0 ? data.DisplayName : data.FileName;
        FileName = data.FileName;
        CreatorDisplayName = data.CreatorDisplayName;
        SkinType = "CustomSkin";
    }
}

class PrestigeSkin : Skin {
    string CategoryType;
    uint CategoryLevel;
    uint Year;

    PrestigeSkin() {}

    PrestigeSkin(CUserPrestige@ data) {
        Id = data.PrestigeId;
        CategoryType = data.CategoryType;
        CategoryLevel = data.CategoryLevel;
        Year = data.Year;
        Name = PrestigeName(data);
        SkinType = "Prestige";
    }

    private string PrestigeName(CUserPrestige@ data) {
        string medal;
        switch (data.CategoryLevel) {
            case 4: medal = "Author"; break;
            case 3: medal = "Gold"; break;
            case 2: medal = "Silver"; break;
            case 1: medal = "Bronze"; break;
            default: medal = tostring(data.CategoryLevel); break;
        }
        return data.Year + " " + data.CategoryType + " " + medal;
    }
}

void LoadFavoriteSkins(GameInfo@ gi, array<Skin@> &out result) {
    auto dataFileMgr = gi.DataFileMgr;
    if (dataFileMgr is null) {
        error("QuickSkinChanger: DataFileMgr not available (are you at the main menu?)");
        return;
    }

    MwId userId = gi.UserId;
    if (userId.Value == 0) {
        error("QuickSkinChanger: no local user found yet");
        return;
    }

    CWebServicesTaskResult_NadeoServicesSkinListScript@ req =
        dataFileMgr.AccountSkin_NadeoServices_GetFavoriteList(userId);
    while (req.IsProcessing) {
        yield();
    }

    if (req.HasSucceeded) {
        auto skins = req.SkinList;
        for (uint i = 0; i < skins.Length; i++) {
            if (skins[i].Type == "Models/CarSport") {
                result.InsertLast(FavoriteSkin(skins[i]));
            }
        }
    }

    if (req.HasFailed) {
        error("QuickSkinChanger: getting favorite skins failed: "
            + req.ErrorType + " | " + req.ErrorCode + " | " + req.ErrorDescription);
    }

    dataFileMgr.TaskResult_Release(req.Id);
}

bool EquipFavoriteSkin(GameInfo@ gi, FavoriteSkin@ skin) {
    auto dataFileMgr = gi.DataFileMgr;
    if (dataFileMgr is null) return false;

    MwId userId = gi.UserId;

    ResetPrestige(gi);

    CWebServicesTaskResult_NadeoServicesSkinScript@ req =
        dataFileMgr.AccountSkin_NadeoServices_Set(userId, skin.Id);
    while (req.IsProcessing) {
        yield();
    }

    bool ok = req.HasSucceeded;
    if (ok) {
        trace("QuickSkinChanger: vehicle skin set to: " + req.Skin.DisplayName);
    }

    if (req.HasFailed) {
        error("QuickSkinChanger: setting skin failed: "
            + req.ErrorType + " | " + req.ErrorCode + " | " + req.ErrorDescription);
    }

    dataFileMgr.TaskResult_Release(req.Id);
    return ok;
}

void LoadPrestigeSkins(GameInfo@ gi, array<Skin@> &out result) {
    auto userMgr = gi.UserManagerScript;
    if (userMgr is null) return;

    MwId userId = gi.UserId;

    CWebServicesTaskResult_UserPrestigeListScript@ req =
        userMgr.Prestige_GetAccountPrestigeList(userId);
    while (req.IsProcessing) {
        yield();
    }

    if (req.HasSucceeded) {
        auto prestiges = req.UserPrestigeList;
        for (uint i = 0; i < prestiges.Length; i++) {
            result.InsertLast(PrestigeSkin(prestiges[i]));
        }
    }

    if (req.HasFailed) {
        error("QuickSkinChanger: getting prestige list failed: "
            + req.ErrorType + " | " + req.ErrorCode + " | " + req.ErrorDescription);
    }

    userMgr.TaskResult_Release(req.Id);
}

bool EquipPrestigeSkin(GameInfo@ gi, PrestigeSkin@ skin) {
    auto userMgr = gi.UserManagerScript;
    if (userMgr is null) return false;

    CWebServicesTaskResult_UserPrestigeScript@ req =
        userMgr.Prestige_SetCurrentAccountPrestige(gi.UserId, skin.Id);
    while (req.IsProcessing) {
        yield();
    }

    bool ok = req.HasSucceeded;
    if (ok) {
        trace("QuickSkinChanger: prestige skin set to: " + skin.Name);
    }

    if (req.HasFailed) {
        error("QuickSkinChanger: setting prestige skin failed: "
            + req.ErrorType + " | " + req.ErrorCode + " | " + req.ErrorDescription);
    }

    userMgr.TaskResult_Release(req.Id);
    return ok;
}

void ResetPrestige(GameInfo@ gi) {
    auto userMgr = gi.UserManagerScript;
    if (userMgr is null) return;

    // Resetting when no prestige is active fails with C-BG-03-01
    // ("Unknown current account prestige"), so only reset if one is set.
    CWebServicesTaskResult_UserPrestigeScript@ cur =
        userMgr.Prestige_GetCurrentAccountPrestige(gi.UserId);
    while (cur.IsProcessing) {
        yield();
    }
    bool hasPrestige = cur.HasUserPrestige;
    userMgr.TaskResult_Release(cur.Id);
    if (!hasPrestige) return;

    CWebServicesTaskResult_UserPrestigeScript@ req =
        userMgr.Prestige_ResetCurrentAccountPrestige(gi.UserId);
    while (req.IsProcessing) {
        yield();
    }

    if (req.HasFailed) {
        error("QuickSkinChanger: resetting prestige failed: "
            + req.ErrorType + " | " + req.ErrorCode + " | " + req.ErrorDescription);
    }

    userMgr.TaskResult_Release(req.Id);
}
