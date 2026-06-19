//
//  DetailCharacterVM.swift
//  RickAndMorty
//
//  Created by silenGSR on 04/05/2026.
//

import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class DetailCharacterVM {
    
    private var character: Character
   
    @ObservationIgnored
    private let aux: String
    
    private let debouncerSearch: Debouncer = .init(timeInSeconds: 5)
    
    var displayImageURL: URL? { character.imageURL }
    var displayName: String { character.name }
    var displayStatus: String {
        "chm_display_status".localized([character.status.display])
    }
    var displaySpecies: String { character.displaySpecies }
    
    var displayGender: String {
        "chm_display_gender".localized([character.gender.display])
    }
    var displaySyncronizedAt: String {
        "chm_display_syncronized_at"
            .localized([character.displaySyncronized])
    }
    
    var displayOriginLocation: String { character.origin.name }
    var displayCurrentLocation: String { character.location.name}
    
    var displayCreatedAt: String {
        "chm_display_created_at"
            .localized([character.displayCreated])
    }
    
    var displayParticipatedEpisodes: String {
        "chm_display_participated_episodes"
            .localized([character.episodeIDs.count])
    }
    
    var errorAlert: Error?
    var isSyncing: Bool = false
    
    var isConnected: Bool {
        networkMonitor.isConnected
    }
    
    var colorConnectivity: Color {
        networkMonitor.isConnected ? .green : .red
    }
    
    
    var needSyncFromServer: Bool {
#if DEBUG
        let minutes: Int = 5
        let timeInterval = TimeInterval(minutes * 60)
#else
        let daysToUpdate: Int = 30
        let timeInterval = TimeInterval(daysToUpdate * 3600 * 24)
#endif
        
        return character.syncronizedDate.addingTimeInterval(timeInterval) < Date()
    }
    
    let networkMonitor: NetworkMonitoring
    let characterRepository: CharacterRepository
    
    init(character: Character,
         characterRepository: CharacterRepository,
         networkMonitor: NetworkMonitoring) {
        
        self.character = character
        self.networkMonitor = networkMonitor
        self.characterRepository = characterRepository
        
        aux = character.name
    }

    func test() {
        
        debouncerSearch.run { [weak self] in
            print("END debouncer - \(self?.aux ?? "")")
        }
    }
    
    func cancelDebouncer() {
        debouncerSearch.cancel()
    }
    
    @discardableResult
    func syncronize() async -> Character? {
        guard !isSyncing else { return nil }
        
        isSyncing = true
        defer {
            isSyncing = false
        }
        
        do {
            let updatedCharacter = try await characterRepository.syncCharacter(id: character.id)
            character = updatedCharacter
            return updatedCharacter
        }
        catch {
            errorAlert = error
            return nil
        }
    }
    
    deinit {
        debouncerSearch.cancel()
        print("deinit DETAIL CHARACTER VM \(aux)")
    }
}
