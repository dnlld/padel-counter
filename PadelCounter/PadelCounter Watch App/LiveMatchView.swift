import SwiftUI

struct LiveMatchView: View {
    @StateObject private var watchConnectivity = WatchConnectivityManager.shared
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Match header
                VStack(spacing: 4) {
                    Text(watchConnectivity.matchData?.matchName ?? "PADEL MATCH")
                        .font(.headline)
                        .fontWeight(.bold)
                        .lineLimit(1)
                    
                    Text("vs \(watchConnectivity.matchData?.opponentName ?? "Opponent")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                // Current game score
                VStack(spacing: 8) {
                    Text("CURRENT GAME")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 20) {
                        // Player score
                        VStack(spacing: 4) {
                            Text("YOU")
                                .font(.caption2)
                                .foregroundColor(.blue)
                                .fontWeight(.medium)
                            
                            Text(watchConnectivity.matchData?.playerPointDisplay ?? "0")
                                .font(.title)
                                .fontWeight(.black)
                                .foregroundColor(.blue)
                        }
                        
                        Text(":")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        // Opponent score
                        VStack(spacing: 4) {
                            Text(watchConnectivity.matchData?.opponentName.uppercased().prefix(8) ?? "OPP")
                                .font(.caption2)
                                .foregroundColor(.red)
                                .fontWeight(.medium)
                                .lineLimit(1)
                            
                            Text(watchConnectivity.matchData?.opponentPointDisplay ?? "0")
                                .font(.title)
                                .fontWeight(.black)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Special state indicator
                    if let matchData = watchConnectivity.matchData {
                        if matchData.isDeuce {
                            Text("DEUCE")
                                .font(.caption)
                                .foregroundColor(.orange)
                                .fontWeight(.bold)
                        } else if matchData.isTiebreak {
                            Text("TIEBREAK")
                                .font(.caption)
                                .foregroundColor(.orange)
                                .fontWeight(.bold)
                        }
                    }
                }
                .padding(.vertical, 8)
                
                // Games score
                VStack(spacing: 6) {
                    Text("GAMES")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 16) {
                        Text("\(watchConnectivity.matchData?.playerGames ?? 0)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        
                        Text("-")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text("\(watchConnectivity.matchData?.opponentGames ?? 0)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                }
                
                // Sets score
                VStack(spacing: 6) {
                    Text("SETS")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 16) {
                        Text("\(watchConnectivity.matchData?.playerSetsWon ?? 0)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        
                        Text("-")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text("\(watchConnectivity.matchData?.opponentSetsWon ?? 0)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                }
                
                // Match duration
                if let duration = watchConnectivity.matchData?.formattedDuration {
                    VStack(spacing: 4) {
                        Text("DURATION")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .fontWeight(.semibold)
                        
                        Text(duration)
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                }
                
                // Match complete indicator
                if watchConnectivity.matchData?.isMatchComplete == true {
                    VStack(spacing: 4) {
                        Text("MATCH COMPLETE")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .fontWeight(.bold)
                        
                        if let winner = watchConnectivity.matchData?.winner {
                            Text("\(winner) WINS!")
                                .font(.headline)
                                .fontWeight(.black)
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(.top, 8)
                }
            }
            .padding()
        }
    }
}

#Preview {
    LiveMatchView()
}