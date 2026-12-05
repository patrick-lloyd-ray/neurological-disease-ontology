## Customize Makefile settings for nd
## 
## If you need to customize your Makefile, make
## changes here rather than in the main Makefile

# ----------------------------------------
# MSPD: Multiple Sclerosis Patient Data Ontology
# ----------------------------------------
# MSPD is a separate ontology kept in this repository. It is edited in
# mspd-edit.owl and has its own import modules in mspd-imports/, built from the
# same mirrors as ND's, so that ND's modules and release are not affected.
#
#   make mspd_test        reason over MSPD
#   make mspd.owl         MSPD with its imports merged in
#   make nd-mspd.owl      ND and MSPD merged, with the axioms that link them
#   make refresh-mspd-imports   rebuild MSPD's import modules
#
# These are not yet part of "make test" or "make prepare_release".

MSPD_SRC =          mspd-edit.owl
MSPD_BRIDGE =       nd-mspd-bridge.owl
MSPD_BASE =         $(URIBASE)/mspd
MSPD_IMPORTDIR =    mspd-imports
MSPD_IMPORTS =      bfo iao obi ro
MSPD_IMPORT_FILES = $(patsubst %, $(MSPD_IMPORTDIR)/%_import.owl, $(MSPD_IMPORTS))
MSPD_SEED =         $(TMPDIR)/mspd_seed.txt

$(MSPD_SEED): $(MSPD_SRC) | $(TMPDIR)
	$(ROBOT) remove --input $< --select imports --trim false \
		query --format csv --query $(SPARQLDIR)/terms.sparql $@

$(MSPD_IMPORTDIR)/%_import.owl: $(MIRRORDIR)/%.owl $(MSPD_SEED) | all_robot_plugins
	if [ $(IMP) = true ]; then $(ROBOT) annotate --input $< --remove-annotations \
		odk:normalize --add-source true \
		extract --term-file $(MSPD_SEED) --force true --copy-ontology-annotations true \
		        --individuals include --method BOT \
		remove $(foreach p, $(ANNOTATION_PROPERTIES), --term $(p)) \
		       --term-file $(MSPD_SEED) --select complement --select annotation-properties \
		odk:normalize --base-iri http://purl.obolibrary.org/obo --subset-decls true --synonym-decls true \
		repair --merge-axiom-annotations true \
		annotate --ontology-iri $(MSPD_BASE)/imports/$*_import.owl \
		         -V $(MSPD_BASE)/releases/$(VERSION)/imports/$*_import.owl --annotation owl:versionInfo $(VERSION) \
		convert -f ofn --output $@.tmp.owl && mv $@.tmp.owl $@; fi

.PRECIOUS: $(MSPD_IMPORTDIR)/%_import.owl

.PHONY: refresh-mspd-imports
refresh-mspd-imports:
	$(MAKE) IMP=true MIR=true PAT=false $(MSPD_IMPORT_FILES) -B

.PHONY: mspd_test
mspd_test: $(MSPD_SRC) $(MSPD_IMPORT_FILES)
	$(ROBOT) reason --input $< --reasoner ELK --equivalent-classes-allowed asserted-only \
		--exclude-tautologies structural --output $(TMPDIR)/mspd-test.owl && rm $(TMPDIR)/mspd-test.owl

mspd.owl: $(MSPD_SRC) $(MSPD_IMPORT_FILES)
	$(ROBOT) merge --input $< \
		reason --reasoner ELK --equivalent-classes-allowed asserted-only --exclude-tautologies structural \
		relax --include-subclass-of true \
		reduce -r ELK --include-subproperties true \
		annotate --ontology-iri $(URIBASE)/mspd.owl -V $(MSPD_BASE)/releases/$(VERSION)/mspd.owl \
		--annotation owl:versionInfo $(VERSION) --output $@.tmp.owl && mv $@.tmp.owl $@

nd-mspd.owl: $(SRC) $(MSPD_SRC) $(MSPD_BRIDGE) $(IMPORT_FILES) $(MSPD_IMPORT_FILES)
	$(ROBOT) merge --input $(SRC) --input $(MSPD_SRC) --input $(MSPD_BRIDGE) \
		reason --reasoner ELK --equivalent-classes-allowed asserted-only --exclude-tautologies structural \
		relax --include-subclass-of true \
		reduce -r ELK --include-subproperties true \
		annotate --ontology-iri $(ONTBASE)/nd-mspd.owl -V $(ONTBASE)/releases/$(VERSION)/nd-mspd.owl \
		--annotation owl:versionInfo $(VERSION) --output $@.tmp.owl && mv $@.tmp.owl $@
