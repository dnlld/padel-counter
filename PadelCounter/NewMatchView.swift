import SwiftUI

struct NewMatchView: View {
    @State private var gameName = ""
    @State private var opponentName = ""
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 15) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    Text("New Match")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Set up your padel match")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 20)
                
                // Form fields
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Game Name")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        TextField("Enter match name", text: $gameName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .font(.body)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Opponent Name")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        TextField("Enter opponent name", text: $opponentName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .font(.body)
                    }
                }
                .padding(.horizontal, 30)
                
                Spacer()
                
                // Action buttons
                VStack(spacing: 15) {
                    NavigationLink(destination: MatchView(gameName: gameName, opponentName: opponentName)) {
                        HStack {
                            Image(systemName: "play.fill")
                                .font(.title2)
                            Text("Start Match")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(canStartMatch ? Color.blue : Color.gray)
                        .cornerRadius(12)
                    }
                    .disabled(!canStartMatch)
                    
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Cancel")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
            }
            .navigationTitle("New Match")
            .navigationBarTitleDisplayMode(.large)
    }
    
    private var canStartMatch: Bool {
        !gameName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !opponentName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

#Preview {
    NewMatchView()
}