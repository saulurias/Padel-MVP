import Foundation
import SwiftData

@MainActor
@Observable
class RotationsViewModel {
    private let rotationRepository: RotationRepository
    private let doublesMatchRepository: DoublesMatchRepository
    private let rotationGenerator: RotationGenerator
    private let dayGroupRepository: DayGroupRepository

    var dayGroup: DayGroup
    var rotations: [Rotation] = []
    var errorMessage: String?
    var isGenerating: Bool = false

    init(
        dayGroup: DayGroup,
        rotationRepository: RotationRepository,
        doublesMatchRepository: DoublesMatchRepository,
        rotationGenerator: RotationGenerator,
        dayGroupRepository: DayGroupRepository
    ) {
        self.dayGroup = dayGroup
        self.rotationRepository = rotationRepository
        self.doublesMatchRepository = doublesMatchRepository
        self.rotationGenerator = rotationGenerator
        self.dayGroupRepository = dayGroupRepository
    }

    func loadRotations() {
        do {
            rotations = try rotationRepository.fetchByDayGroup(dayGroup)
        } catch {
            errorMessage = "Failed to load rotations: \(error.localizedDescription)"
        }
    }

    func generateRotations() {
        isGenerating = true
        errorMessage = nil

        do {
            try rotationGenerator.generateRotations(for: dayGroup)
            loadRotations()
        } catch let error as RotationGenerationError {
            errorMessage = error.message
        } catch {
            errorMessage = "Failed to generate rotations: \(error.localizedDescription)"
        }

        isGenerating = false
    }

    func deleteRotations() {
        do {
            try rotationGenerator.deleteRotations(for: dayGroup)
            loadRotations()
        } catch {
            errorMessage = "Failed to delete rotations: \(error.localizedDescription)"
        }
    }

    func hasRotations() -> Bool {
        return rotationGenerator.hasRotations(for: dayGroup)
    }

    func fetchMatch(for rotation: Rotation) -> DoublesMatch? {
        do {
            return try doublesMatchRepository.fetchByRotation(rotation)
        } catch {
            errorMessage = "Failed to fetch match: \(error.localizedDescription)"
            return nil
        }
    }

    func fetchPlayers() -> [Player] {
        do {
            return try dayGroupRepository.fetchPlayers(for: dayGroup)
        } catch {
            errorMessage = "Failed to fetch players: \(error.localizedDescription)"
            return []
        }
    }

    func updateMatchScore(_ match: DoublesMatch, scoreTeam1: Int?, scoreTeam2: Int?) {
        do {
            try doublesMatchRepository.updateScore(match, scoreTeam1: scoreTeam1, scoreTeam2: scoreTeam2)
            loadRotations()
        } catch let error as ScoreValidationError {
            errorMessage = error.message
        } catch {
            errorMessage = "Failed to update score: \(error.localizedDescription)"
        }
    }

    func fetchPlayersForMatch(_ match: DoublesMatch) -> [UUID: Player] {
        do {
            return try doublesMatchRepository.fetchPlayersForMatch(match)
        } catch {
            errorMessage = "Failed to fetch players: \(error.localizedDescription)"
            return [:]
        }
    }
}
