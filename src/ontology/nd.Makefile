## Customize Makefile settings for nd
## 
## If you need to customize your Makefile, make
## changes here rather than in the main Makefile

# ----------------------------------------
# MSPD products (prototype)
# ----------------------------------------
# MSPD is edited in mspd-edit.owl. It shares ND's import modules but refers to
# no ND term. These rules build MSPD on its own and ND merged with MSPD.
# They are not yet part of "make test" or "make prepare_release".

MSPD_SRC = mspd-edit.owl

mspd.owl: $(MSPD_SRC) $(IMPORT_FILES)
	$(ROBOT) merge --input $< \
		reason --reasoner ELK --equivalent-classes-allowed asserted-only --exclude-tautologies structural \
		relax --include-subclass-of true \
		reduce -r ELK --include-subproperties true \
		annotate --ontology-iri $(ONTBASE)/mspd.owl -V $(ONTBASE)/releases/$(VERSION)/mspd.owl \
		--annotation owl:versionInfo $(VERSION) --output $@.tmp.owl && mv $@.tmp.owl $@

nd-mspd.owl: $(SRC) $(MSPD_SRC) $(IMPORT_FILES)
	$(ROBOT) merge --input $(SRC) --input $(MSPD_SRC) \
		reason --reasoner ELK --equivalent-classes-allowed asserted-only --exclude-tautologies structural \
		relax --include-subclass-of true \
		reduce -r ELK --include-subproperties true \
		annotate --ontology-iri $(ONTBASE)/nd-mspd.owl -V $(ONTBASE)/releases/$(VERSION)/nd-mspd.owl \
		--annotation owl:versionInfo $(VERSION) --output $@.tmp.owl && mv $@.tmp.owl $@

.PHONY: mspd_test
mspd_test: $(MSPD_SRC) $(IMPORT_FILES)
	$(ROBOT) reason --input $< --reasoner ELK --equivalent-classes-allowed asserted-only \
		--exclude-tautologies structural --output $(TMPDIR)/mspd-test.owl && rm $(TMPDIR)/mspd-test.owl
