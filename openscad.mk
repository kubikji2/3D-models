# openscad.mk: export the parts of an OpenSCAD project to STL; only the parts whose geometry changed
# are rendered again, the slowest parts first
#
# The layout of a project (any depth under the repository):
#   <project>/Makefile                  include $(shell git rev-parse --show-toplevel)/openscad.mk
#   <project>/parts/<set>/<name>.scad   one printed part: include the model, call one module
#   <project>/parts/<name>.scad         (a part without a set is fine too)
#   <project>/stl/<set>/<name>.stl      the output, mirrors parts/
#
# Usage (in the project directory):
#   make [-j N]          all parts (-j N: N parts at once; add -O to keep the output of a part together)
#   make <set> ...       the parts of the sets (the subdirectories of parts/)
#   make stl/<set>/<name>.stl
#   make order           the parts in the order they would be rendered, with their last render time
#   make clean           remove the output directory
#
# Variables (on the command line, or in the project Makefile before the include):
#   OPENSCAD   the OpenSCAD binary (default: openscad from PATH)
#   PARTS_DIR  the directory of the part files (default: parts)
#   OUT        the output directory (default: stl)
#
# How it works, for each part (all files next to its STL):
#   <name>.csg.stamp  the part is evaluated and exported as a CSG tree (fast, no CGAL); this runs whenever
#                     the part file or anything it uses changes (listed in <name>.csg.stamp.deps by
#                     OpenSCAD -d: the model, the defaults, solidpp, deez-nuts ...); the echo output (e.g.
#                     the [KD] lines) goes to <name>.log
#   <name>.csg        the CSG tree; replaced only when it differs, so it is the fingerprint of the geometry
#   <name>.stl        rendered from the .csg (the slow part) only when the .csg changed; the render
#                     messages are added to <name>.log and the render time is kept in <name>.time
#   'make' runs in two passes: first all the CSG trees, then the STLs ordered by their last render time
#   (the slowest first, so the longest render does not start last); parts never rendered go first,
#   ordered by the size of their CSG tree
#
# The part files must be deterministic (no rands() without a seed, no $t), and must not import() files
# that are generated: the .csg holds only the path of an imported file, not its content.

OPENSCAD  ?= openscad
PARTS_DIR ?= parts
OUT       ?= stl

PART_FILES := $(sort $(shell find $(PARTS_DIR) -name '*.scad' 2> /dev/null))
STLS       := $(patsubst $(PARTS_DIR)/%.scad,$(OUT)/%.stl,$(PART_FILES))
SETS       := $(sort $(foreach f,$(PART_FILES),$(if $(findstring /,$(f:$(PARTS_DIR)/%=%)),$(firstword $(subst /, ,$(f:$(PARTS_DIR)/%=%))))))

# the STLs of the goal: all of them, or those of the sets in SET (passed to the two passes)
SET      ?=
SELECTED := $(if $(strip $(SET)),$(filter $(foreach s,$(SET),$(OUT)/$(s)/%),$(STLS)),$(STLS))

.PHONY: all clean order __csgs __stls $(SETS)
.DELETE_ON_ERROR:
.SECONDARY:
.DEFAULT_GOAL := all

all:
	@$(MAKE) --no-print-directory __csgs SET=
	@$(MAKE) --no-print-directory __stls SET=

$(SETS):
	@$(MAKE) --no-print-directory __csgs SET="$(filter $(SETS),$(MAKECMDGOALS))"
	@$(MAKE) --no-print-directory __stls SET="$(filter $(SETS),$(MAKECMDGOALS))"

clean:
	rm -rf $(OUT)

# the first pass: the CSG trees of the selected parts
__csgs: $(SELECTED:.stl=.csg.stamp)

# the second pass: the selected STLs, the slowest first (computed only for this goal, when the .csg exist)
ifneq ($(filter __stls order,$(MAKECMDGOALS)),)
ORDERED := $(shell for s in $(SELECTED); do \
        b=$${s%.stl}; \
        if [ -f "$$b.time" ]; then echo "1 $$(cat "$$b.time") $$s"; \
        else echo "2 $$(stat -c %s "$$b.csg" 2> /dev/null || echo 0) $$s"; fi; \
    done | sort -k1,1nr -k2,2gr | cut -d' ' -f3)
endif

__stls: $(ORDERED)

order:
	@for s in $(ORDERED); do \
	    b=$${s%.stl}; \
	    if [ -f "$$b.time" ]; then printf '%8s s  %s\n' "$$(cat "$$b.time")" "$$s"; \
	    else printf '%8s    %s  (CSG %s B)\n' "new" "$$s" "$$(stat -c %s "$$b.csg" 2> /dev/null || echo ?)"; fi; \
	done

# OpenSCAD gets absolute paths: it works in the directory of its input file (parts/...), and with a
# relative output path the 2021.01 CSG export wrote nothing (and still exited with success)
ABS_OUT = $(abspath $(OUT))

# evaluate a part to its CSG tree; replace the .csg only if it differs
$(OUT)/%.csg.stamp: $(PARTS_DIR)/%.scad
	@mkdir -p $(@D)
	@echo "== $<"
	@rm -f $(OUT)/$*.tmp.csg
	@if ! $(OPENSCAD) -d $(ABS_OUT)/$*.csg.stamp.deps -o $(ABS_OUT)/$*.tmp.csg $(abspath $<) 2> $(OUT)/$*.log \
	    || [ ! -s $(OUT)/$*.tmp.csg ]; then \
	    echo "   FAILED (or no CSG written), the end of $(OUT)/$*.log:"; \
	    tail -n 15 $(OUT)/$*.log | sed 's/^/   /'; \
	    rm -f $(OUT)/$*.tmp.csg $(OUT)/$*.csg; \
	    exit 1; \
	fi
	@grep -E "WARNING|ERROR" $(OUT)/$*.log | sed 's/^/   /' || true
	@# the target of the list is the temporary file (an absolute path): make it the stamp
	@sed -i 's|^[^:]*\.tmp\.csg:|$@:|' $@.deps
	@# an empty rule for every file used (like gcc -MP): a renamed or deleted file is not an error
	@tr ' \t\\' '\n\n\n' < $@.deps | grep -v -e '^$$' -e ':$$' | sed 's/$$/:/' >> $@.deps
	@if cmp -s $(OUT)/$*.tmp.csg $(OUT)/$*.csg; then rm $(OUT)/$*.tmp.csg; else mv $(OUT)/$*.tmp.csg $(OUT)/$*.csg; fi
	@touch $@

# the .csg is made by its stamp; make looks at its time again, so an unchanged .csg renders nothing
$(OUT)/%.csg: $(OUT)/%.csg.stamp
	@test -f $@ || { echo "   $@ is missing, run make again"; rm -f $<; exit 1; }

# render the STL from the CSG tree, and keep the render time for the ordering
$(OUT)/%.stl: $(OUT)/%.csg
	@echo "   rendering $@"
	@rm -f $@
	@start=$$(date +%s.%N); \
	if ! $(OPENSCAD) -o $(ABS_OUT)/$*.stl $(ABS_OUT)/$*.csg 2>> $(OUT)/$*.log || [ ! -s $@ ]; then \
	    echo "   FAILED (or no STL written), the end of $(OUT)/$*.log:"; \
	    tail -n 15 $(OUT)/$*.log | sed 's/^/   /'; \
	    exit 1; \
	fi; \
	awk -v a="$$start" -v b="$$(date +%s.%N)" 'BEGIN { printf "%.1f\n", b - a }' > $(OUT)/$*.time

-include $(STLS:.stl=.csg.stamp.deps)