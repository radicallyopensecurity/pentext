# Builds PenText documents with Saxon-HE and Apache FOP (fop on PATH).
# make report|offerte|document|csv|html|json [SOURCE=dir] [TARGET=dir]; make sample builds the sample report.
SOURCE        ?= source
TARGET        ?= target
JAVA          ?= java
FOP           ?= fop
SHA256SUM     ?= $(shell command -v sha256sum >/dev/null 2>&1 && echo sha256sum || echo shasum -a 256)
SAXON_VERSION  = 10.9
SAXON_SHA256   = 491d8edf4ec811d15c2b2417b007218b9b938f15e4dfbad004025beb4e70e960
SAXON          = target/tools/Saxon-HE-$(SAXON_VERSION).jar
XSLT           = $(JAVA) -jar $(SAXON) -xi

all: report

report offerte document: %: $(TARGET)/%.pdf

csv: $(TARGET)/report.csv
html: $(TARGET)/report.html
json: $(TARGET)/report.json

sample:
	$(MAKE) report SOURCE=sample-report/source TARGET=target/sample-report

# findings of the report on standard output
export-csv export-json: export-%: $(SAXON)
	@$(XSLT) -s:$(SOURCE)/report.xml -xsl:xslt/findings2$*.xsl

$(TARGET)/%.pdf: $(TARGET)/%.fo
	$(FOP) -c fonts/fop.conf $< $@

$(TARGET)/%.fo: $(SOURCE)/%.xml $(SAXON)
	@mkdir -p $(@D)
	$(XSLT) -s:$< -xsl:xslt/generate_$*.xsl -o:$@

$(TARGET)/report.csv: $(SOURCE)/report.xml $(SAXON)
	$(XSLT) -s:$< -xsl:xslt/findings2csv.xsl -o:$@

$(TARGET)/report.html: $(SOURCE)/report.xml $(SAXON)
	$(XSLT) -s:$< -xsl:xslt/generate_html_report.xsl -o:$@

$(TARGET)/report.json: $(SOURCE)/report.xml $(SAXON)
	$(XSLT) -s:$< -xsl:xslt/findings2json.xsl -o:$@

$(SAXON):
	@mkdir -p $(@D)
	curl -fsSL -o $@.part https://repo1.maven.org/maven2/net/sf/saxon/Saxon-HE/$(SAXON_VERSION)/Saxon-HE-$(SAXON_VERSION).jar
	echo "$(SAXON_SHA256)  $@.part" | $(SHA256SUM) -c -
	mv $@.part $@

clean:
	rm -f $(TARGET)/*.fo $(TARGET)/*.pdf $(TARGET)/*.csv $(TARGET)/*.html $(TARGET)/*.json

distclean:
	rm -rf target

# keep the FO files for debugging
.SECONDARY:

.PHONY: all report offerte document csv html json sample export-csv export-json clean distclean
