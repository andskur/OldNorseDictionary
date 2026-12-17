//
//  WordServiceTests.swift
//  OldNorseDictionaryTests
//
//  Created by Andrey Skurlatov on 30.7.23..
//

import XCTest
@testable import OldNorseDictionary

class WordServiceTests: XCTestCase {

    var wordService: WordService!

    override func setUp() {
        super.setUp()
        wordService = WordService()
    }

    override func tearDown() {
        wordService = nil
        super.tearDown()
    }

    func testLoadWordsData() {
        wordService.loadWords()
        XCTAssertFalse(wordService.words.isEmpty)
    }

    func testWordsDataHasNoExamples() {
        wordService.loadWords()
        XCTAssertFalse(wordService.words.isEmpty)
        for word in wordService.words {
            XCTAssertTrue(word.examples.isEmpty, "Expected no examples for \(word.oldNorseWord)")
        }
    }

    func testWordsDataHasNoDuplicateHeadwords() {
        wordService.loadWords()
        let headwords = wordService.words.map { $0.oldNorseWord }
        XCTAssertEqual(Set(headwords).count, headwords.count)
        let lowercasedHeadwords = headwords.map { $0.lowercased() }
        XCTAssertEqual(Set(lowercasedHeadwords).count, lowercasedHeadwords.count)
    }

    func testWordsDataHasNoInflectedHeadwords() {
        wordService.loadWords()
        let headwords = Set(wordService.words.map { $0.oldNorseWord })
        for inflected in ["eru", "eigu", "kunnu", "megu", "unnu", "þat"] {
            XCTAssertFalse(headwords.contains(inflected), "Unexpected inflected headword: \(inflected)")
        }
    }

    func testParticipleGlossesArePastNotPresent() {
        wordService.loadWords()
        let byHeadword = Dictionary(uniqueKeysWithValues: wordService.words.map { ($0.oldNorseWord, $0) })

        let dainn = byHeadword["dáinn"]
        XCTAssertNotNil(dainn)
        XCTAssertEqual(dainn?.type, .participle)
        XCTAssertEqual(dainn?.englishTranslation, "dead, deceased")
        XCTAssertFalse(dainn?.englishTranslation.lowercased().contains("dying") ?? true)

        let etinn = byHeadword["etinn"]
        XCTAssertNotNil(etinn)
        XCTAssertEqual(etinn?.type, .participle)
        XCTAssertEqual(etinn?.englishTranslation, "eaten, consumed")
        XCTAssertFalse(etinn?.englishTranslation.lowercased().contains("eating") ?? true)

        let punctuation = CharacterSet(charactersIn: ",.;:()")
        for word in wordService.words where word.type == .participle {
            let tokens = word.englishTranslation
                .lowercased()
                .split(whereSeparator: { $0.isWhitespace })
                .map { String($0).trimmingCharacters(in: punctuation) }
            XCTAssertFalse(
                tokens.contains(where: { $0.hasSuffix("ing") }),
                "Past participle \(word.oldNorseWord) has present-participle gloss: \(word.englishTranslation)"
            )
        }
    }

    func testFilterWords() {
        // Load the words data
        wordService.loadWords()

        // Test case 1: Test that a specific query returns the correct words
        var filteredWords = wordService.filterWords(wordService.words, with: "brandr", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("brandr"))
        }

        // Test case 2: Test that a query with no matches returns an empty array
        filteredWords = wordService.filterWords(wordService.words, with: "noMatches", searchDirection: .oldNorseToRussian)
        XCTAssertTrue(filteredWords.isEmpty)

        filteredWords = wordService.filterWords(wordService.words, with: "brandar", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("brandr"))
        }
        
        filteredWords = wordService.filterWords(wordService.words, with: "brand", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("brandr"))
        }
        
        filteredWords = wordService.filterWords(wordService.words, with: "branda", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("brandr"))
        }
        
        filteredWords = wordService.filterWords(wordService.words, with: "brandi", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("brandr"))
        }
        
        filteredWords = wordService.filterWords(wordService.words, with: "brandum", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("brandr"))
        }
        
        filteredWords = wordService.filterWords(wordService.words, with: "brands", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("brandr"))
        }
        
        filteredWords = wordService.filterWords(wordService.words, with: "hefi", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("hafa"))
        }
        
        filteredWords = wordService.filterWords(wordService.words, with: "höfum", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("hafa"))
        }
        
        filteredWords = wordService.filterWords(wordService.words, with: "hefir", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("hafa"))
        }
        
        filteredWords = wordService.filterWords(wordService.words, with: "hafið", searchDirection: .oldNorseToRussian)
        for word in filteredWords {
            XCTAssertTrue(word.oldNorseWord.contains("hafa"))
        }
    }


    func testSearchWords() {
        // Load the words data
        wordService.loadWords()

        // Test case 1: Test that an empty query returns all words
        var searchedWords = wordService.searchWords(for: "", searchDirection: .oldNorseToRussian, wordType: nil)
        XCTAssertEqual(searchedWords.count, wordService.words.count)
        
        // Test case 2: Test that a specific query returns the correct words
        searchedWords = wordService.searchWords(for: "brandr", searchDirection: .oldNorseToRussian, wordType: nil)
        for word in searchedWords {
            XCTAssertTrue(word.oldNorseWord.contains("brandr"))
        }

        // Test case 3: Test that a query with no matches returns an empty array
        searchedWords = wordService.searchWords(for: "noMatches", searchDirection: .oldNorseToRussian, wordType: nil)
        XCTAssertTrue(searchedWords.isEmpty)

        // Test case 4: Test that a specific word type returns the correct words
        let specificWordType = WordType.adverb // Replace with a valid word type
        searchedWords = wordService.searchWords(for: "", searchDirection: .oldNorseToRussian, wordType: specificWordType)
        for word in searchedWords {
            XCTAssertEqual(word.type, specificWordType)
        }
    }
}
