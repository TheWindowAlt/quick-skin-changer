class GameInfo {
    CTrackMania@ app;

    GameInfo() {
        @app = cast<CTrackMania@>(GetApp());
    }

    CGameUserManagerScript@ UserManagerScript {
        get const {
            return app.UserManagerScript;
        }
    }

    CGameDataFileManagerScript@ DataFileMgr {
        get const {
            if (app.MenuManager is null) return null;
            auto maniaApp = app.MenuManager.MenuCustom_CurrentManiaApp;
            if (maniaApp is null) return null;
            return maniaApp.DataFileMgr;
        }
    }

    MwId UserId {
        get const {
            auto userMgr = UserManagerScript;
            if (userMgr is null || userMgr.Users.Length < 1) {
                return MwId();
            }
            return userMgr.Users[0].Id;
        }
    }
}
