################################################################################
#
# esp-linux-hello-python
#
################################################################################

ESP_LINUX_HELLO_PYTHON_VERSION = $(ESP_LINUX_EXAMPLES_VERSION)
ESP_LINUX_HELLO_PYTHON_SITE = $(ESP_LINUX_EXAMPLES_SITE)
ESP_LINUX_HELLO_PYTHON_SITE_METHOD = $(ESP_LINUX_EXAMPLES_SITE_METHOD)
ESP_LINUX_HELLO_PYTHON_SUBDIR = examples/get-started/hello-python
ESP_LINUX_HELLO_PYTHON_LICENSE = Apache-2.0, CC0-1.0
ESP_LINUX_HELLO_PYTHON_LICENSE_FILES = LICENSE \
	$(ESP_LINUX_HELLO_PYTHON_SUBDIR)/Makefile
ESP_LINUX_HELLO_PYTHON_DEPENDENCIES = python3
ESP_LINUX_HELLO_PYTHON_OVERRIDE_SRCDIR_RSYNC_EXCLUSIONS = \
	--exclude=/docs/_build

define ESP_LINUX_HELLO_PYTHON_INSTALL_TARGET_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/$(ESP_LINUX_HELLO_PYTHON_SUBDIR) \
		DESTDIR="$(TARGET_DIR)" install
endef

$(eval $(generic-package))
