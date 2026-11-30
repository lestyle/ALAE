//
//  AlaeRamadanAttributes.swift
//  30/11 : compte a rebours iftar / sahour sur l'ecran verrouille.
//  ⚠️ Fichier commun aux DEUX targets : l'app ALAE et l'extension widget.
//
import Foundation
import ActivityKit

struct AlaeRamadanAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var debut: Date
        var fin: Date
        var titre: String   // deja traduit par l'app : « Iftar dans »…
        var heure: String   // « Maghrib · 18:06 »
    }
}
