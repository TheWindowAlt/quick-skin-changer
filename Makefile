PLUGIN_DIR ?= /home/thewindowstreamz/.local/share/Steam/steamapps/compatdata/2225070/pfx/drive_c/users/steamuser/OpenplanetNext/Plugins/quick-skin-changer

PLUGIN_OP := quick-skin-changer.op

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
