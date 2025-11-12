//
//  WordJumbleViewModel.swift
//  WordJumble
//
//  Created by Eliric on 11/10/25.
//


import SwiftUI
import AVFAudio

@Observable
@MainActor
final class WordJumbleViewModel {
    static let maximumGuesses = 8
    
    // Dependencies
    private let soundPlayer: SoundPlaying
    
    // MARK: - Game State
    var wordsGuessed = 0
    var wordsMissed = 0
    var guessesRemaining = maximumGuesses
    var wordToGuess = ""
    var revealedWord = ""
    var lettersGuessed = ""
    var guessedLetter = ""
    var imageName = "flower8"
    var gameStatusMessage = "How many guesses to uncover the hidden word"
    var playAgainHidden = true
    var playAgainButtonLabel = "Another word?"
    var currentWordIndex = 0
    
    let wordsToGuess = ["SWIFT", "DOG", "CAT", "MOBILE", "LAPTOP"]
    
    // MARK: - Init
    init(soundPlayer: SoundPlaying? = nil) {
        // Instantiate inside the MainActor context
        self.soundPlayer = soundPlayer ?? AVSoundPlayer()
        startNewWord()
    }
    // MARK: - Game Logic
    
    func guessALetter() {
        guard !guessedLetter.isEmpty else { return }
        lettersGuessed += guessedLetter
        updateRevealedWord()
        updateGamePlay()
        guessedLetter = ""
    }
    
    private func updateRevealedWord() {
        revealedWord = wordToGuess.map { letter in
            lettersGuessed.contains(String(letter)) ? String(letter) : "_"
        }.joined(separator: " ")
    }
    
    private func updateGamePlay() {
        if !wordToGuess.contains(lettersGuessed.last ?? " ") {
            guessesRemaining -= 1
            imageName = "wilt\(guessesRemaining)"
            soundPlayer.playSound(named: "incorrect")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                self.imageName = "flower\(self.guessesRemaining)"
            }
        } else {
            soundPlayer.playSound(named: "correct")
        }
        
        if !revealedWord.contains("_") {
            // Win
            gameStatusMessage = "You guessed it! It took you \(lettersGuessed.count) guesses to guess the word."
            wordsGuessed += 1
            currentWordIndex += 1
            playAgainHidden = false
            soundPlayer.playSound(named: "word-guessed")
        } else if guessesRemaining == 0 {
            // Lose
            gameStatusMessage = "Sorry, you're all out of guesses."
            wordsMissed += 1
            currentWordIndex += 1
            playAgainHidden = false
            soundPlayer.playSound(named: "word-not-guessed")
        } else {
            // Ongoing
            gameStatusMessage = "You've made \(lettersGuessed.count) guess\(lettersGuessed.count == 1 ? "" : "es")"
        }
        
        if currentWordIndex == wordsToGuess.count {
            playAgainButtonLabel = "Restart game?"
            gameStatusMessage += "\nYou've tried all of the words. Restart from the beginning?"
        }
    }
    
    func startNewWord() {
        if currentWordIndex >= wordsToGuess.count {
            currentWordIndex = 0
            wordsGuessed = 0
            wordsMissed = 0
            playAgainButtonLabel = "Another word?"
        }
        
        wordToGuess = wordsToGuess[currentWordIndex]
        revealedWord = String(repeating: "_ ", count: wordToGuess.count).trimmingCharacters(in: .whitespaces)
        lettersGuessed = ""
        guessesRemaining = Self.maximumGuesses
        imageName = "flower\(guessesRemaining)"
        gameStatusMessage = "How many guesses to uncover the hidden word"
        playAgainHidden = true
    }
}
