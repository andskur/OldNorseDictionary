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
        let allowedPairCounts: [String: Int] = ["brenna|verb": 2]
        var pairCounts: [String: Int] = [:]
        for word in wordService.words {
            let key = "\(word.oldNorseWord.lowercased())|\(word.type.rawValue)"
            pairCounts[key, default: 0] += 1
        }
        for (key, count) in pairCounts {
            let expectedMax = allowedPairCounts[key] ?? 1
            XCTAssertEqual(count, expectedMax, "Unexpected count \(count) for headword/type pair \(key)")
        }
        XCTAssertEqual(pairCounts["brenna|verb"], 2)
    }

    func testWordsDataHasNoInflectedHeadwords() {
        wordService.loadWords()
        let headwords = Set(wordService.words.map { $0.oldNorseWord })
        for inflected in ["eru", "eigu", "kunnu", "megu", "unnu", "þat"] {
            XCTAssertFalse(headwords.contains(inflected), "Unexpected inflected headword: \(inflected)")
        }

        let verbHeadwords = Set(wordService.words.filter { $0.type == .verb }.map { $0.oldNorseWord })
        for infinitive in ["vera", "eiga", "kunna", "mega", "unna"] {
            XCTAssertTrue(verbHeadwords.contains(infinitive), "Missing infinitive verb headword: \(infinitive)")
        }
    }

    func testParticipleGlossesArePastNotPresent() throws {
        wordService.loadWords()
        let participles = wordService.words.filter { $0.type == .participle }
        let byHeadword = Dictionary(participles.map { ($0.oldNorseWord, $0) }, uniquingKeysWith: { first, _ in first })
        let headwordCounts = Dictionary(grouping: participles, by: { $0.oldNorseWord }).mapValues { $0.count }
        for (headword, count) in headwordCounts {
            XCTAssertEqual(count, 1, "Duplicate participle headword: \(headword)")
        }

        let dainn = byHeadword["dáinn"]
        XCTAssertNotNil(dainn)
        XCTAssertEqual(dainn?.englishTranslation, "dead, deceased")
        XCTAssertFalse(dainn?.englishTranslation.lowercased().contains("dying") ?? true)

        let etinn = byHeadword["etinn"]
        XCTAssertNotNil(etinn)
        XCTAssertEqual(etinn?.englishTranslation, "eaten, consumed")
        XCTAssertFalse(etinn?.englishTranslation.lowercased().contains("eating") ?? true)

        let truaðr = byHeadword["trúaðr"]
        XCTAssertNotNil(truaðr)
        XCTAssertEqual(truaðr?.englishTranslation, "believing, faithful")
        XCTAssertEqual(truaðr?.russianTranslation, "верующий, верный")

        let styrðr = byHeadword["stýrðr"]
        XCTAssertNotNil(styrðr)
        XCTAssertEqual(styrðr?.russianTranslation, "управленный, направленный")

        // trúaðr and unnaðr are lexicalized as adjectives in Old Norse ("believing, faithful"; "beloved, dear").
        let allowedPresentMarkers: Set<String> = ["trúaðr", "unnaðr"]
        let punctuation = CharacterSet(charactersIn: ",.;:()")
        let russianPresentRegex = try NSRegularExpression(
            pattern: "(ющ|ящ|ущ|ащ|ем|им)(ий|ый|ая|яя|ое|ее|ие|ые|его|ого|ему|ому|им|ым|ем|ом|ей|ой|ую|юю|их|ых|ими|ыми)$"
        )

        for word in participles where !allowedPresentMarkers.contains(word.oldNorseWord) {
            let englishTokens = word.englishTranslation
                .lowercased()
                .split(whereSeparator: { $0.isWhitespace })
                .map { String($0).trimmingCharacters(in: punctuation) }
            XCTAssertFalse(
                englishTokens.contains(where: { $0.hasSuffix("ing") }),
                "Past participle \(word.oldNorseWord) has present-participle English gloss: \(word.englishTranslation)"
            )

            let russianTokens = word.russianTranslation
                .lowercased()
                .split(whereSeparator: { $0.isWhitespace })
                .map { String($0).trimmingCharacters(in: punctuation) }
            for token in russianTokens {
                let range = NSRange(token.startIndex..., in: token)
                XCTAssertNil(
                    russianPresentRegex.firstMatch(in: token, range: range),
                    "Past participle \(word.oldNorseWord) has present-participle Russian gloss '\(token)' in '\(word.russianTranslation)'"
                )
            }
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
