BUNDLE = mise exec ruby@4 -- bundle

.PHONY: app
app:
	$(BUNDLE) check
	FASTLANE_SKIP_UPDATE_CHECK=1 $(BUNDLE) exec fastlane build
