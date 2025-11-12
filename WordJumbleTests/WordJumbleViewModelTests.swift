//
//  WordJumbleViewModelTests.swift
//  WordJumble
//
//  Created by Eliric on 11/10/25.
//


import XCTest
@testable import WordJumble

final class MockSoundPlayer: SoundPlaying {
    private(set) var playedSounds: [String] = []
    func playSound(named name: String) {
        playedSounds.append(name)
    }
}

@MainActor
final class WordJumbleViewModelTests: XCTestCase {
    
    func testInitialState() {
        let vm = WordJumbleViewModel()
        XCTAssertEqual(vm.wordsGuessed, 0)
        XCTAssertEqual(vm.wordsMissed, 0)
        XCTAssertEqual(vm.guessesRemaining, WordJumbleViewModel.maximumGuesses)
        XCTAssertFalse(vm.wordToGuess.isEmpty)
        XCTAssertTrue(vm.revealedWord.contains("_"))
        XCTAssertTrue(vm.playAgainHidden)
    }
    
    func testCorrectLetterGuess() {
        let vm = WordJumbleViewModel()
        vm.wordToGuess = "DOG"
        vm.guessedLetter = "D"
        vm.guessALetter()
        
        XCTAssertTrue(vm.revealedWord.contains("D"))
        XCTAssertEqual(vm.guessesRemaining, WordJumbleViewModel.maximumGuesses)
        XCTAssertTrue(vm.gameStatusMessage.contains("You've made"))
    }
    
    func testIncorrectLetterGuessDecreasesGuessesRemaining() {
        let vm = WordJumbleViewModel()
        vm.wordToGuess = "CAT"
        vm.guessedLetter = "Z"
        vm.guessALetter()
        
        XCTAssertEqual(vm.guessesRemaining, WordJumbleViewModel.maximumGuesses - 1)
        XCTAssertTrue(vm.imageName.contains("wilt"))
    }
    
    func testWinningTheWord() {
        let vm = WordJumbleViewModel()
        vm.wordToGuess = "HI"
        vm.revealedWord = "_ _"
        
        for letter in ["H", "I"] {
            vm.guessedLetter = letter
            vm.guessALetter()
        }
        
        XCTAssertTrue(vm.gameStatusMessage.contains("You guessed it"))
        XCTAssertEqual(vm.wordsGuessed, 1)
        XCTAssertFalse(vm.playAgainHidden)
    }
    
    func testLosingTheWordAfterMaxIncorrectGuesses() {
        let vm = WordJumbleViewModel()
        vm.wordToGuess = "HI"
        vm.revealedWord = "_ _"
        
        for _ in 1...WordJumbleViewModel.maximumGuesses {
            vm.guessedLetter = "Z"
            vm.guessALetter()
        }
        
        XCTAssertTrue(vm.gameStatusMessage.contains("Sorry"))
        XCTAssertEqual(vm.wordsMissed, 1)
        XCTAssertFalse(vm.playAgainHidden)
    }
    
    func testStartNewWordResetsState() {
        let vm = WordJumbleViewModel()
        vm.wordsGuessed = 2
        vm.wordsMissed = 1
        vm.guessesRemaining = 0
        vm.playAgainHidden = false
        
        vm.startNewWord()
        
        XCTAssertEqual(vm.guessesRemaining, WordJumbleViewModel.maximumGuesses)
        XCTAssertTrue(vm.playAgainHidden)
        XCTAssertTrue(vm.revealedWord.contains("_"))
        XCTAssertFalse(vm.wordToGuess.isEmpty)
    }
    
    func testIncorrectGuessPlaysIncorrectSound() {
        let mockPlayer = MockSoundPlayer()
        let vm = WordJumbleViewModel(soundPlayer: mockPlayer)
        vm.wordToGuess = "CAT"
        vm.guessedLetter = "Z"
        vm.guessALetter()
        
        XCTAssertTrue(mockPlayer.playedSounds.contains("incorrect"))
    }

}
