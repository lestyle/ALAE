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
        var heure: String   // « Iftar à 18:06 »
        var theme: String? = nil  // 12/12 : theme choisi dans l'app -> fond de la carte (gold = Istabraq)
    }
}
