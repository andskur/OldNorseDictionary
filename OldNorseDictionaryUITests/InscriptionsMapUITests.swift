import XCTest

@MainActor
final class InscriptionsMapUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(
            app.staticTexts["Words"].exists || app.staticTexts["Words"].waitForExistence(timeout: 25),
            "App should finish loading signed packs and show Words tab"
        )
        return app
    }

    private func tapTab(_ app: XCUIApplication, _ name: String) {
        let tabButton = app.tabBars.buttons[name]
        if tabButton.exists {
            tabButton.tap()
            return
        }
        let matching = app.buttons.matching(NSPredicate(format: "label == %@", name))
        XCTAssertTrue(matching.firstMatch.exists || matching.firstMatch.waitForExistence(timeout: 5), "Expected tab button \(name)")
        matching.element(boundBy: matching.count - 1).tap()
    }

    private func openInscriptions(_ app: XCUIApplication) {
        tapTab(app, "Inscriptions")
        XCTAssertTrue(
            app.buttons["inscriptions-view-mode-map"].waitForExistence(timeout: 15),
            "Expected List / Map switch on Inscriptions"
        )
    }

    private func visibleSheetRows(in app: XCUIApplication) -> [XCUIElement] {
        let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'map-sheet-row-'")).allElementsBoundByIndex
        let bounds = app.frame
        return rows.filter { el in
            el.exists && el.isHittable
                && el.frame.width > 40
                && el.frame.height >= 40
                && el.frame.minY >= bounds.minY
                && el.frame.maxY <= bounds.maxY
        }
    }

    func testMapSwitchSheetVisibleRowsBackAndFilters() {
        let app = launchApp()
        openInscriptions(app)

        let listBtn = app.buttons["inscriptions-view-mode-list"]
        if listBtn.exists && listBtn.isHittable {
            listBtn.tap()
        }
        let mapBtn = app.buttons["inscriptions-view-mode-map"]
        XCTAssertTrue(mapBtn.waitForExistence(timeout: 5))
        mapBtn.tap()

        let sheet = app.otherElements["map-bottom-sheet"].firstMatch
        let sheetToggle = app.buttons["map-sheet-toggle"].firstMatch
        XCTAssertTrue(sheetToggle.waitForExistence(timeout: 15), "Expected map bottom sheet toggle")

        // Pan the map gently.
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.42))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.38, dy: 0.46))
        start.press(forDuration: 0.05, thenDragTo: end)

        // Expand bottom sheet and assert rows are genuinely visible with non-zero frames.
        sheetToggle.tap()
        let deadline = Date().addingTimeInterval(8)
        var shownRows: [XCUIElement] = []
        while Date() < deadline {
            shownRows = visibleSheetRows(in: app)
            if !shownRows.isEmpty { break }
            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        }
        XCTAssertGreaterThan(shownRows.count, 0, "Bottom sheet must display visible, hittable rows with non-zero frames")

        // Open a find from the sheet and verify its Where it was found card appears (scroll if below fold).
        shownRows[0].tap()
        let backToMap = app.buttons["map-back-to-map"].firstMatch
        let navBack = app.navigationBars.buttons.firstMatch
        let miniMap = app.descendants(matching: .any)["find-where-found-map"].firstMatch
        let whereHeader = app.staticTexts["Where it was found"].firstMatch
        var foundWhereCard = miniMap.waitForExistence(timeout: 4) || whereHeader.exists
        for _ in 0..<8 where !foundWhereCard {
            let s = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.78))
            let e = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25))
            s.press(forDuration: 0.05, thenDragTo: e)
            foundWhereCard = miniMap.waitForExistence(timeout: 1.5) || whereHeader.exists
        }
        XCTAssertTrue(foundWhereCard, "Expected Where it was found card on find page")

        // Go back and confirm we return to Map with the sheet still present.
        let duoBack = app.buttons["BackButton"].firstMatch
        let filteredNavBack = app.navigationBars.buttons.matching(
            NSPredicate(format: "label != 'Save' AND label != 'Saved'")
        ).firstMatch
        if backToMap.exists && backToMap.isHittable {
            backToMap.tap()
        } else if duoBack.exists && duoBack.isHittable {
            duoBack.tap()
        } else if filteredNavBack.exists && filteredNavBack.isHittable {
            filteredNavBack.tap()
        } else if navBack.exists && navBack.isHittable {
            navBack.tap()
        } else {
            XCTFail("Expected a hittable back button on find page")
        }
        XCTAssertTrue(sheet.waitForExistence(timeout: 6) || sheetToggle.waitForExistence(timeout: 6), "Going back must restore the map and sheet")

        // Open Filters panel and confirm Runes group IS visible for Old Norse (Younger + Medieval).
        let filtersBtn = app.buttons["inscriptions-filters-button"].firstMatch
        XCTAssertTrue(filtersBtn.waitForExistence(timeout: 5))
        filtersBtn.tap()
        XCTAssertTrue(app.staticTexts["Filters"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Runes"].exists, "Old Norse has Younger and Medieval runes, so Runes filter group must be visible")

        let showBtn = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Show '")).firstMatch
        if showBtn.exists && showBtn.isHittable {
            showBtn.tap()
        } else {
            let doneBtn = app.buttons["Done"].firstMatch
            if doneBtn.exists { doneBtn.tap() }
        }

        // Verify 0-match state and Clear all.
        let searchField = app.textFields.firstMatch
        if searchField.waitForExistence(timeout: 5) {
            searchField.tap()
            searchField.typeText("zzzzqqqq\n")
            XCTAssertTrue(
                app.staticTexts["No inscriptions match"].waitForExistence(timeout: 6),
                "Expected empty state when no inscriptions match"
            )
            let clearBtn = app.buttons["map-empty-clear-all"].firstMatch
            if clearBtn.exists && clearBtn.isHittable {
                clearBtn.tap()
            } else {
                let listClear = app.buttons["inscriptions-empty-clear-all"].firstMatch
                XCTAssertTrue(listClear.waitForExistence(timeout: 4))
                listClear.tap()
            }
            XCTAssertTrue(sheetToggle.waitForExistence(timeout: 6), "Expected map sheet after clearing empty search")
        }

        // Switch back to List so default preference stays clean.
        if listBtn.exists && listBtn.isHittable {
            listBtn.tap()
        }
    }

    func testWordPageSteinnOpensFullMap() {
        let app = launchApp()
        let searchField = app.textFields.firstMatch
        XCTAssertTrue(searchField.waitForExistence(timeout: 8), "Expected Words search field")
        searchField.tap()
        searchField.typeText("steinn\n")

        let steinn = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", "steinn")).firstMatch
        XCTAssertTrue(steinn.waitForExistence(timeout: 12), "Expected steinn in search results")
        steinn.tap()

        let openMap = app.buttons["word-open-map-button"].firstMatch
        for _ in 0..<10 where !openMap.exists {
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.78))
            let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25))
            start.press(forDuration: 0.05, thenDragTo: end)
        }
        XCTAssertTrue(openMap.waitForExistence(timeout: 10), "Expected Open the map button inside Carved on card")
        XCTAssertTrue(
            app.staticTexts["978 of 980 are on the map"].exists,
            "Expected steinn word map caption '978 of 980 are on the map'"
        )
        openMap.tap()

        let wordChip = app.buttons["inscriptions-word-filter-chip"].firstMatch
        XCTAssertTrue(wordChip.waitForExistence(timeout: 12), "Expected word filter chip on map after tapping Open the map")
        XCTAssertTrue(app.buttons["map-sheet-toggle"].waitForExistence(timeout: 12), "Expected map sheet after jumping from word page")
    }
}
