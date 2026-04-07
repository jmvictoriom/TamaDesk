import Foundation

public enum BehaviorStateType: String, Equatable {
    case idle, walk, sleep, eat, play, celebrate, beg
}

public enum PetAction {
    case eat, play, celebrate
}
