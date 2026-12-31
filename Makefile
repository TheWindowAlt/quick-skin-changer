# Openplanet plugin build + install for KDevelop's Custom Build System.
#
# Targets:
#   build   — packages info.toml + src/ into QuickSkinChanger.op
#   install — copies the plugin source folder into your Openplanet plugins dir
#   clean   — removes the packaged .op

# Edit this if your Openplanet plugins folder moves (note: it must NOT be named
# the same as the .op, or Openplanet sees two copies of the same plugin).
PLUGIN_DIR ?= /home/thewindowstreamz/.local/share/Steam/steamapps/compatdata/2225070/pfx/drive_c/users/steamuser/OpenplanetNext/Plugins/QuickSkinChanger

PLUGIN_OP := QuickSkinChanger.op

.PHONY: build install clean

build: $(PLUGIN_OP)

$(PLUGIN_OP): info.toml $(wildcard src/*.as)
	rm -f $@
	zip -r $@ info.toml src

install:
	mkdir -p "$(PLUGIN_DIR)"
	rsync -a --delete info.toml src/ "$(PLUGIN_DIR)/"

clean:
	rm -f $(PLUGIN_OP)
