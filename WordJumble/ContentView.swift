//
//  ContentView.swift
//  WordJumble
//
//  Created by Eliric on 11/9/25.
//
//

import SwiftUI

struct ContentView: View {
    @State private var viewModel = WordJumbleViewModel()
    @FocusState private var textFieldIsFocused: Bool
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading) {
                    Text("Word Guessed: \(viewModel.wordsGuessed)")
                    Text("Word Missed: \(viewModel.wordsMissed)")
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Word to Guess: \(viewModel.wordsToGuess.count - viewModel.wordsGuessed - viewModel.wordsMissed)")
                    Text("Word in Game: \(viewModel.wordsToGuess.count)")
                }
            }
            .padding(.horizontal)
            
            Spacer()
            
            Text(viewModel.gameStatusMessage)
                .font(.title)
                .multilineTextAlignment(.center)
                .frame(height: 80)
                .minimumScaleFactor(0.5)
                .padding()
            
            Text(viewModel.revealedWord)
                .font(.title)
            
            if viewModel.playAgainHidden {
                HStack {
                    TextField("", text: $viewModel.guessedLetter)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 30)
                        .keyboardType(.asciiCapable)
                        .submitLabel(.done)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                        .focused($textFieldIsFocused)
                        .onChange(of: viewModel.guessedLetter) {
                            viewModel.guessedLetter = viewModel.guessedLetter.trimmingCharacters(in: .letters.inverted)
                            if let last = viewModel.guessedLetter.last {
                                viewModel.guessedLetter = String(last).uppercased()
                            }
                        }
                        .onSubmit {
                            viewModel.guessALetter()
                            textFieldIsFocused = false
                        }
                    
                    Button("Guess a Letter") {
                        viewModel.guessALetter()
                        textFieldIsFocused = false
                    }
                    .buttonStyle(.bordered)
                    .tint(.mint)
                    .disabled(viewModel.guessedLetter.isEmpty)
                }
            } else {
                Button(viewModel.playAgainButtonLabel) {
                    viewModel.startNewWord()
                }
                .buttonStyle(.borderedProminent)
                .tint(.mint)
            }
            
            Spacer()
            
            Image(viewModel.imageName)
                .resizable()
                .scaledToFit()
                .animation(.easeIn(duration: 0.75), value: viewModel.imageName)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    ContentView()
}
