import SwiftUI

public struct ManagePlayersSheetView: View {
    @EnvironmentObject var stateManager: GameStateManager
    @Environment(\.dismiss) var dismiss
    
    @State private var playerToQuit: Player? = nil
    @State private var showConfirmAlert: Bool = false
    
    public var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Manage Players")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(AppTheme.gold)
                    Text("Remove a player from active play at any point")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(AppTheme.textDim)
                }
                Spacer()
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(AppTheme.textDim)
                }
            }
            .padding(.top, 16)
            .padding(.horizontal, 16)
            
            if let game = stateManager.activeGame {
                let activePlayers = game.activePlayers
                let canQuit = activePlayers.count > 2
                
                ScrollView {
                    VStack(spacing: 12) {
                        if !canQuit {
                            Text("At least 2 active players are required to continue the game.")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(AppTheme.textDim)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.bottom, 2)
                        }
                        
                        ForEach(activePlayers, id: \.position) { player in
                            let currentTotal: Int = {
                                if let lastScored = game.rounds.last(where: { !$0.cumulativeScores.isEmpty }) {
                                    return lastScored.cumulativeScores[player.position] ?? 0
                                }
                                return 0
                            }()
                            
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text(player.name.uppercased())
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(AppTheme.text)
                                        
                                        Text("ACTIVE")
                                            .font(.system(size: 10, weight: .black))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(AppTheme.feltLight)
                                            .foregroundColor(AppTheme.success)
                                            .cornerRadius(6)
                                    }
                                    
                                    Text("Score: \(currentTotal) pts")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(AppTheme.textDim)
                                }
                                
                                Spacer()
                                
                                Button(action: {
                                    playerToQuit = player
                                    showConfirmAlert = true
                                }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "xmark.circle.fill")
                                        Text("Quit Game")
                                    }
                                    .font(.system(size: 13, weight: .bold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(canQuit ? AppTheme.danger.opacity(0.2) : AppTheme.feltLight)
                                    .foregroundColor(canQuit ? AppTheme.danger : AppTheme.textDim)
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(canQuit ? AppTheme.danger.opacity(0.6) : AppTheme.border, lineWidth: 1)
                                    )
                                }
                                .disabled(!canQuit)
                            }
                            .padding(12)
                            .background(AppTheme.cardBg)
                            .cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.border, lineWidth: 1))
                        }
                    }
                    .padding(.horizontal, 16)
                }
            } else {
                Text("No active game")
                    .font(.system(size: 15))
                    .foregroundColor(AppTheme.textDim)
                    .padding()
            }
            
            PrimaryGoldButton(title: "Done", iconName: nil) {
                dismiss()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
        .feltBackground()
        .alert("Quit Game?", isPresented: $showConfirmAlert) {
            Button("Yes, Quit Game", role: .destructive) {
                if let p = playerToQuit {
                    stateManager.quitPlayer(playerIndex: p.position)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            if let p = playerToQuit {
                Text("Does \(p.name.uppercased()) really want to quit? Their name will be removed from the screen, remaining players' order & dealer will reset, and remaining scores stay intact.")
            } else {
                Text("Are you sure this player wants to quit?")
            }
        }
    }
}
