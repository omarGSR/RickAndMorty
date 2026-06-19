//
//  DetailCharacterView.swift
//  RickAndMorty
//
//  Created by silenGSR on 04/05/2026.
//

import SwiftUI

struct DetailCharacterView: View {
    
    @State var viewModel: DetailCharacterVM
    let onCharacterSyncronized: (Character) -> Void
    
    let verticalSectionSpacing: CGFloat = Spacing.quarter
    
    init(viewModel: DetailCharacterVM,
         onCharacterSyncronized: @escaping (Character) -> Void = { _ in }) {
        _viewModel = State(initialValue: viewModel)
        self.onCharacterSyncronized = onCharacterSyncronized
    }
    
    var body: some View {
        ScrollView {
            
            header
            
            colorBoxConnectivity
            
            sectionInfo
            sectionLocation
                .padding(.top, -Spacing.regular)
            sectionSync
                .padding(.top, -Spacing.regular)
                .padding(.bottom, Spacing.regular)
            
            Spacer()
        }
        .errorAlert(error: $viewModel.errorAlert)
        
        .onAppear {
            viewModel.test()
        }
        .onDisappear {
         //  better in viewmodel deinit
         //   viewModel.cancelDebouncer()
        }
    }
    
    private var header: some View {
        VStack(spacing: verticalSectionSpacing) {
            
            RemoteImageView(url: viewModel.displayImageURL)
                .frame(width: 150, height: 150)
                .clipShape(RoundedRectangle(cornerRadius: Radius.card))
            
            Text(viewModel.displayName)
                .titleItemStyle()
                .padding(.top, Spacing.regular)
            
            Text(viewModel.displaySpecies)
                .descriptionItemStyle(color: .primary)
            
            Text(viewModel.displayStatus)
                .descriptionItemStyle()
        }
        .padding(Spacing.regular)
    }
    
    private var colorBoxConnectivity: some View {
        HStack(spacing: Spacing.double) {
            
            VStack {
                Text("direct\naccess")
                    .font(.footnote)
                Rectangle()
                    .fill(viewModel.networkMonitor.isConnected ? .green : .red)
                    .frame(width: 30, height: 30)
            }
            
            VStack {
                Text("computed\nvariable")
                    .font(.footnote)
                Rectangle()
                    .fill(viewModel.isConnected ? .green : .red)
                    .frame(width: 30, height: 30)
            }
            
            VStack {
                Text("vm.color\n")
                    .font(.footnote)
                Rectangle()
                    .fill(viewModel.colorConnectivity)
                    .frame(width: 30, height: 30)
            }
        }
    }
    
    private var sectionInfo: some View {
        
        GroupBox {
            VStack(alignment: .leading, spacing: verticalSectionSpacing) {
                
                Spacer()
                
                Text(viewModel.displayGender)
                    .descriptionItemStyle(color: .primary)
                Text(viewModel.displayParticipatedEpisodes)
                    .descriptionItemStyle(color: .primary)
                Text(viewModel.displayCreatedAt)
                    .descriptionItemStyle(color: .primary)
            }
            .padding(.leading, Spacing.regular)
            .frame(maxWidth: .infinity, alignment: .leading)
            
        } label : {
            Text("cdv_info_section")
                .titleItemStyle(color: .secondary)
        }
        .padding(Spacing.regular)
    }
    
    private var sectionLocation: some View {
        
        GroupBox {
            VStack(alignment: .leading, spacing: verticalSectionSpacing) {
                Spacer()
                
                Text("cdv_location_origin")
                    .descriptionItemStyle()
                
                Text(viewModel.displayOriginLocation)
                    .descriptionItemStyle(color: .primary)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                Spacer()
                Text("cdv_location_current")
                    .descriptionItemStyle()
                
                Text(viewModel.displayCurrentLocation)
                    .descriptionItemStyle(color: .primary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(.leading, Spacing.regular)
            .frame(maxWidth: .infinity, alignment: .leading)
            
        } label : {
            Text("cdv_location_section")
                .titleItemStyle(color: .secondary)
            
        }
        .padding(Spacing.regular)
    }
    
    private var sectionSync: some View {
        GroupBox {
            VStack(alignment: .center, spacing: verticalSectionSpacing) {
                
                Spacer()
                
                if viewModel.isSyncing {
                    LoadingSpinner()
                } else {
                    Button("sync") {
                        Task {
                            if let updatedCharacter = await viewModel.syncronize() {
                                onCharacterSyncronized(updatedCharacter)
                            }
                        }
                    }
                    .disabled(!viewModel.needSyncFromServer)
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(.leading, Spacing.regular)
            
        } label : {
            Text(viewModel.displaySyncronizedAt)
                .titleItemStyle(color: .secondary)
            
        }
        .padding(Spacing.regular)
    }
}


#Preview {
    
    let character = Character(id: 1,
                              name: "Rick Sanches",
                              statusRaw: "Alive",
                              species: "Human",
                              type: nil,
                              genderRaw: "Male",
                              origin: CharacterPlace(name: "unknown",
                                                     id: nil),
                              location: CharacterPlace(name: "unknown",
                                                       id: nil),
                              imageURL: URL(string: "https://rickandmortyapi.com/api/character/avatar/1.jpeg"), episodeIDs: [1,2,3],
                              createdDate: Date(),
                              syncronizedDate: Date())
    
    let vm = AppContainer.shared.makeDetailCharacterVM(character: character)
    
    DetailCharacterView(viewModel: vm)
    Spacer()
}
