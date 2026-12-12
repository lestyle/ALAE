//
//  ALAEWidget.swift
//  ALAE — Widget écran d'accueil : PROCHAINE PRIÈRE + compte à rebours + date Hijri
//
//  ⚠️ Ce fichier appartient à la TARGET DU WIDGET (ALAEWidgetExtension),
//     PAS à la target ALAE de l'app. (Voir WIDGET-XCODE.md.)
//
//  Données : lues depuis l'App Group partagé "group.com.alae.misbaha.ALAE.shared".
//  L'app (ViewController) y écrit les horaires de prière (prayerTimings) + la ville.
//  Le compte à rebours utilise Text(date, style:.relative) → se met à jour tout seul.
//  Conforme App Store : aucun son, aucune vibration — affichage uniquement.
//

import WidgetKit
import ActivityKit
import SwiftUI
import UIKit

// MARK: - App Group (doit être IDENTIQUE côté app et côté widget)
let kAppGroup = "group.com.alae.misbaha.ALAE.shared"

// MARK: - Palette (accordée à l'app : Noir & Or)
private let kBg      = Color(red: 0.055, green: 0.063, blue: 0.078)
private let kBg2     = Color(red: 0.13,  green: 0.10,  blue: 0.055)
private let kGold    = Color(red: 0.78,  green: 0.647, blue: 0.357)
private let kGoldLt  = Color(red: 0.957, green: 0.847, blue: 0.608)
private let kGoldDeep = Color(red: 0.788, green: 0.604, blue: 0.290)
private let kText    = Color(red: 0.96,  green: 0.93,  blue: 0.86)
private let kTextDim = Color(red: 0.66,  green: 0.61,  blue: 0.52)

// Dégradé or (texte) : reproduit le fondu doré vertical du mockup HTML.
private let goldGradient = LinearGradient(colors: [kGoldLt, kGold, kGoldDeep], startPoint: .top, endPoint: .bottom)
private func textShadow<V: View>(_ v: V) -> some View { v.shadow(color: .black.opacity(0.85), radius: 3, x: 0, y: 1).shadow(color: .black.opacity(0.6), radius: 6) }
// Dégradé « soie dorée » horizontal, réservé à l'heure (comme l'animation CSS du mockup).
// Dégradé « soie dorée » horizontal, réservé à l'heure (comme l'animation CSS du mockup).
private let shineGradient = LinearGradient(colors: [
    Color(red:0.52,green:0.28,blue:0.10), Color(red:0.78,green:0.48,blue:0.18),
    Color(red:0.96,green:0.72,blue:0.34), Color(red:1.0, green:0.90,blue:0.58),
    Color(red:1.0, green:0.95,blue:0.72), Color(red:0.98,green:0.76,blue:0.38),
    Color(red:0.68,green:0.38,blue:0.14), Color(red:0.94,green:0.68,blue:0.30),
    Color(red:1.0, green:0.88,blue:0.54)
], startPoint: .topLeading, endPoint: .bottomTrailing)
// Degrade clair pour les PETITS textes (dhikr, date hijri, compte a rebours).
// shineGradient commence par un brun tres sombre : sur un fond noir, la moitie
// des lettres fines disparaissait. Ici toutes les etapes restent claires.
private let legibleGold = LinearGradient(colors: [
    Color(red:0.98,green:0.86,blue:0.60), Color(red:1.0, green:0.95,blue:0.78),
    Color(red:0.94,green:0.79,blue:0.50), Color(red:1.0, green:0.93,blue:0.72)
], startPoint: .leading, endPoint: .trailing)
// Version adoucie du même dégradé — pour la liste des prières (moins de contraste).
private let softShineGradient = LinearGradient(colors: [
    Color(red:0.86,green:0.58,blue:0.26), Color(red:0.98,green:0.78,blue:0.44),
    Color(red:1.0, green:0.93,blue:0.70), Color(red:0.96,green:0.74,blue:0.38),
    Color(red:0.98,green:0.90,blue:0.72)
], startPoint: .topLeading, endPoint: .bottomTrailing)

// Variantes du dégradé « or qui coule », réservées à l'heure. Une variante clairement
// différente est choisie à chaque rafraîchissement du widget (voir AlaeEntry.timeGradientSeed).
private let timeGradientVariants: [LinearGradient] = [
    // 0 — Or classique
    LinearGradient(colors: [Color(red:0.55,green:0.34,blue:0.10), Color(red:0.95,green:0.78,blue:0.48),
                             Color(red:1.0,green:0.98,blue:0.90), Color(red:0.85,green:0.58,blue:0.15)],
                    startPoint: .topLeading, endPoint: .bottomTrailing),
    // 1 — Or rosé / champagne
    LinearGradient(colors: [Color(red:0.50,green:0.28,blue:0.22), Color(red:0.92,green:0.68,blue:0.58),
                             Color(red:1.0,green:0.93,blue:0.85), Color(red:0.80,green:0.50,blue:0.42)],
                    startPoint: .topLeading, endPoint: .bottomTrailing),
    // 2 — Bronze / ambre
    LinearGradient(colors: [Color(red:0.36,green:0.22,blue:0.06), Color(red:0.78,green:0.48,blue:0.14),
                             Color(red:0.98,green:0.80,blue:0.42), Color(red:0.55,green:0.32,blue:0.08)],
                    startPoint: .topLeading, endPoint: .bottomTrailing),
    // 3 — Or pâle / platine
    LinearGradient(colors: [Color(red:0.58,green:0.53,blue:0.38), Color(red:0.90,green:0.87,blue:0.72),
                             Color(red:1.0,green:1.0,blue:0.96), Color(red:0.78,green:0.72,blue:0.55)],
                    startPoint: .topLeading, endPoint: .bottomTrailing),
    // 4 — Or antique profond
    LinearGradient(colors: [Color(red:0.30,green:0.18,blue:0.04), Color(red:0.62,green:0.40,blue:0.10),
                             Color(red:0.90,green:0.70,blue:0.30), Color(red:0.45,green:0.28,blue:0.06)],
                    startPoint: .topLeading, endPoint: .bottomTrailing)
]

// MARK: - Prières (ordre + libellés)
// Clés telles qu'écrites par l'app dans prayerTimings.
private let kPrayerKeys = ["Fajr", "Sunrise", "Dhuhr", "Asr", "Maghrib", "Isha"]
// Libellés FR translittérés voulus par l'utilisateur.
private let kPrayerFr   = ["Alfajr", "Chourouk", "Dohr", "Aasr", "Magreb", "Ichaa"]
private let kPrayerAr   = ["الفجر", "الشروق", "الظهر", "العصر", "المغرب", "العشاء"]

// Dhikr affiché en bas du widget.
private let kDhikr1 = "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ"
private let kDhikr2 = "سُبْحَانَ اللَّهِ الْعَظيمِ"

// Polices du mockup HTML : Scheherazade New (arabe) + Cormorant Garamond (chiffres/latin).
// Fichiers ScheherazadeNew-Regular.ttf et CormorantGaramond-Medium.ttf ajoutés à la target du widget
// (+ déclarés dans son Info.plist sous « Fonts provided by application »).
// Repli automatique sur la police système si l'un des deux fichiers n'est pas encore dans la target.
private func arFont(_ size: CGFloat) -> Font {
    UIFont(name: "ScheherazadeNew-Regular", size: size) != nil ? Font.custom("ScheherazadeNew-Regular", size: size) : .system(size: size, weight: .medium)
}
// Variante plus épaisse (Medium) — utilisée uniquement pour le nom de prière du widget moyen.
private func arFontMedium(_ size: CGFloat) -> Font {
    UIFont(name: "ScheherazadeNew-Medium", size: size) != nil ? Font.custom("ScheherazadeNew-Medium", size: size)
    : (UIFont(name: "ScheherazadeNew-Regular", size: size) != nil ? Font.custom("ScheherazadeNew-Regular", size: size) : .system(size: size, weight: .semibold))
}
// Police du nom de prière (الفجر…) : même police « Amiri Quran » que la page Horaires de l'app.
// Fichier AmiriQuran.ttf à ajouter à la target du widget (Fonts provided by application).
// ESSAI — Aref Ruqaa (calligraphie Ruq'ah), pour le nom de priere arabe du widget MOYEN.
// Fichier ArefRuqaa-Bold.ttf a ajouter a la target du widget + Info.plist.
private func arefFont(_ size: CGFloat) -> Font {
    for name in ["ArefRuqaa-Regular", "ArefRuqaa-Bold"] {
        if UIFont(name: name, size: size) != nil { return Font.custom(name, size: size) }
    }
    return arFontMedium(size)
}
private func prayerNameFont(_ size: CGFloat) -> Font {
    for name in ["Amiri-Bold", "Amiri-Regular", "ScheherazadeNew-Medium"] {
        if UIFont(name: name, size: size) != nil { return Font.custom(name, size: size) }
    }
    return .system(size: size, weight: .bold)
}
private func amiriRegularFont(_ size: CGFloat) -> Font {
    prayerNameFont(size)
}
// Nom PostScript reel du fichier AmiriQuran.ttf : « AmiriQuran-Regular ».
private func quranFont(_ size: CGFloat) -> Font {
    for name in ["AmiriQuran-Regular", "AmiriQuran", "ScheherazadeNew-Regular"] {
        if UIFont(name: name, size: size) != nil { return Font.custom(name, size: size) }
    }
    return .system(size: size, weight: .medium)
}
// ATTENTION : le fichier livre sous le nom « CormorantGaramond-Medium.ttf » contient
// en realite la graisse Light — son nom PostScript est « CormorantGaramond-Light ».
// On essaie donc les deux noms, sinon iOS ne trouve rien et tombe sur la police systeme.
private func serifFont(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
    for name in ["CormorantGaramond-Medium", "CormorantGaramond-Light", "CormorantGaramond-Regular"] {
        if UIFont(name: name, size: size) != nil { return Font.custom(name, size: size) }
    }
    return .system(size: size, weight: weight, design: .serif)
}

struct PrayerItem { let fr: String; let ar: String; let time: String; let date: Date }

private func countdownString(_ target: Date) -> String {
    let mins = Int(max(0, target.timeIntervalSinceNow / 60))
    if mins >= 60 { return "Dans \(mins / 60)h \(String(format: "%02d", mins % 60))min" }
    return "Dans \(mins) min"
}

// MARK: - Timeline Entry
struct AlaeEntry: TimelineEntry {
    let date: Date
    let nextFr: String
    let nextAr: String
    let nextTime: String     // "23:40"
    let nextDate: Date       // pour le compte à rebours
    let city: String
    let hijri: String
    let all: [PrayerItem]    // toutes les prières du jour (format moyen)
    let dhikrToday: Int      // compteur du jour (partagé par l'app, 0 si absent)

    // Change de manière visible à chaque rafraîchissement du widget (une variante par entry).
    var timeGradient: LinearGradient {
        let seed = Int(date.timeIntervalSince1970 / 60) % timeGradientVariants.count
        return timeGradientVariants[seed]
    }
}

// MARK: - Lecture des données partagées
enum AlaeData {
    static func hijriString(for date: Date) -> String {
        var cal = Calendar(identifier: .islamicUmmAlQura)
        cal.locale = Locale(identifier: "ar")
        let df = DateFormatter()
        df.calendar = cal
        df.locale = Locale(identifier: "ar_SA@numbers=latn")
        df.dateFormat = "d MMMM yyyy"
        return df.string(from: date)
    }

    /// Construit la liste des prières du jour + trouve la prochaine.
    static func compute(now: Date = Date()) -> AlaeEntry {
        let ud = UserDefaults(suiteName: kAppGroup)
        let timings = (ud?.dictionary(forKey: "prayerTimings") as? [String: String]) ?? [:]
        let city = ud?.string(forKey: "prayerCity") ?? ""
        let dhikrToday = ud?.integer(forKey: "dhikrTodayCount") ?? 0
        let hijri = hijriString(for: now)

        let cal = Calendar.current
        let startOfDay = cal.startOfDay(for: now)

        var items: [PrayerItem] = []
        for (i, key) in kPrayerKeys.enumerated() {
            guard let t = timings[key], t.contains(":") else { continue }
            let parts = t.split(separator: ":")
            guard parts.count >= 2, let h = Int(parts[0]), let m = Int(parts[1]) else { continue }
            let d = cal.date(byAdding: .minute, value: h * 60 + m, to: startOfDay) ?? now
            items.append(PrayerItem(fr: kPrayerFr[i], ar: kPrayerAr[i], time: String(format: "%02d:%02d", h, m), date: d))
        }

        // Prochaine prière = première dont l'heure est > maintenant ; sinon Fajr de demain.
        var next = items.first(where: { $0.date > now })
        if next == nil, let first = items.first {
            let tomorrow = cal.date(byAdding: .day, value: 1, to: first.date) ?? first.date
            next = PrayerItem(fr: first.fr, ar: first.ar, time: first.time, date: tomorrow)
        }
        let n = next ?? PrayerItem(fr: "—", ar: "", time: "--:--", date: now.addingTimeInterval(3600))
        return AlaeEntry(date: now, nextFr: n.fr, nextAr: n.ar, nextTime: n.time,
                         nextDate: n.date, city: city, hijri: hijri, all: items, dhikrToday: dhikrToday)
    }
}
// MARK: - Provider
struct AlaeProvider: TimelineProvider {
    func placeholder(in context: Context) -> AlaeEntry { AlaeData.compute() }
    func getSnapshot(in context: Context, completion: @escaping (AlaeEntry) -> Void) {
        completion(AlaeData.compute())
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<AlaeEntry>) -> Void) {
        let entry = AlaeData.compute()
        // Rafraîchit à l'heure de la prochaine prière (+5 s) pour passer à la suivante ;
        // filet de sécurité à 30 min max.
        let soon = min(entry.nextDate.addingTimeInterval(5),
                       Date().addingTimeInterval(30 * 60))
        completion(Timeline(entries: [entry], policy: .after(soon)))
    }
}

// MARK: - Fond commun : SOIE noir & or dessinée en SwiftUI (aucune image externe requise)
private struct AlaeBackground: View {
    private let g0 = Color(red: 0.05,  green: 0.045, blue: 0.03)   // presque noir chaud
    private let g1 = Color(red: 0.17,  green: 0.12,  blue: 0.05)   // brun doré sombre
    private let g2 = Color(red: 0.42,  green: 0.30,  blue: 0.10)   // or moyen
    private let g3 = Color(red: 0.72,  green: 0.55,  blue: 0.22)   // or clair (reflet)

    var body: some View {
        ZStack {
            Image("WidgetSilkDark")
                .resizable()
                .scaledToFill()
            // La photo de fond accroche trop la lumiere : on la ternit legerement
            // pour que l'or du texte reste au premier plan.
            Color.black.opacity(0.38)
        }
        .clipShape(ContainerRelativeShape())
    }
}

// MARK: - Cadre OR fin & élégant (incrusté 3 pt → jamais tronqué par les coins)
private struct GoldFrameView: View {
    private let redDeep = Color(red: 0.48, green: 0.18, blue: 0.06)   // #7a2f10
    private let redAmb  = Color(red: 0.76, green: 0.40, blue: 0.06)   // #c1650f
    private let goldLt  = Color(red: 1.00, green: 0.91, blue: 0.66)   // #ffe9a8
    private let glint   = Color(red: 1.00, green: 0.99, blue: 0.94)   // #fffdf0
    private let amber   = Color(red: 0.72, green: 0.48, blue: 0.10)   // #b8791a
    private let bronze  = Color(red: 0.48, green: 0.20, blue: 0.06)   // #7a3410
    private let gold    = Color(red: 0.91, green: 0.63, blue: 0.13)   // #e8a020
    private let cream   = Color(red: 1.00, green: 0.96, blue: 0.85)   // #fff6d8
    // Cadre noir : noir mat de base, parcouru de quelques reflets gris brillants
    // (meme construction angulaire que la version or, seules les couleurs changent).
    private let inkDeep = Color(red: 0.03, green: 0.03, blue: 0.035)  // noir profond
    private let ink     = Color(red: 0.09, green: 0.09, blue: 0.10)   // noir mat
    private let inkLift = Color(red: 0.20, green: 0.20, blue: 0.22)   // gris ardoise
    private let sheenLt = Color(red: 0.42, green: 0.42, blue: 0.45)   // reflet brillant
    private var sheen: AngularGradient {
        AngularGradient(gradient: Gradient(stops: [
            .init(color: inkDeep, location: 0.00),
            .init(color: ink,     location: 0.08),
            .init(color: inkLift, location: 0.15),
            .init(color: sheenLt, location: 0.19),
            .init(color: inkLift, location: 0.25),
            .init(color: ink,     location: 0.34),
            .init(color: inkDeep, location: 0.44),
            .init(color: inkLift, location: 0.50),
            .init(color: sheenLt, location: 0.54),
            .init(color: ink,     location: 0.64),
            .init(color: inkLift, location: 0.74),
            .init(color: sheenLt, location: 0.80),
            .init(color: ink,     location: 0.88),
            .init(color: inkDeep, location: 0.94),
            .init(color: inkDeep, location: 1.00)
        ]), center: .center)
    }
    let scale: CGFloat
    var body: some View {
        // Un seul tracé partagé : strokeBorder insère chaque trait vers l'intérieur de
        // lineWidth/2. Avec des largeurs différentes, chaque trait avait donc son propre
        // rayon de coin → le cadre paraissait décalé dans les angles. Ici les trois traits
        // ont la MÊME largeur, donc le même centre et le même arrondi.
        // Noir mat sur toute la longueur, avec DEUX endroits seulement ou la lumiere
        // accroche (haut-droit et bas-gauche), comme un fil tordu qui capte un reflet.
        let w = 3.5 * scale
        let lit = AngularGradient(gradient: Gradient(stops: [
            .init(color: ink,     location: 0.00),
            .init(color: ink,     location: 0.10),
            .init(color: inkLift, location: 0.15),
            .init(color: sheenLt, location: 0.19),
            .init(color: inkLift, location: 0.23),
            .init(color: ink,     location: 0.30),
            .init(color: ink,     location: 0.60),
            .init(color: inkLift, location: 0.65),
            .init(color: sheenLt, location: 0.69),
            .init(color: inkLift, location: 0.73),
            .init(color: ink,     location: 0.80),
            .init(color: ink,     location: 1.00)
        ]), center: .center)
        ZStack {
            ContainerRelativeShape()
                .strokeBorder(ink, lineWidth: w)
                .shadow(color: Color.black.opacity(0.7), radius: 3 * scale)
            ContainerRelativeShape()
                .strokeBorder(lit, lineWidth: w)
        }
    }
}

// MARK: - Toile du widget : fond soie + cadre or incrusté (compile iOS 16 & 17)

// MARK: - Fond pleine surface
// .background() ne couvre que la zone de contenu : sur iOS 17+ les marges que le systeme
// ajoute autour restent au fond blanc par defaut (bandes blanches a gauche et a droite).
// .containerBackground remplit tout le widget, marges comprises. Repli sur .background
// pour iOS 16 et pour une compilation avec un SDK anterieur a iOS 17.
private extension View {
    @ViewBuilder func alaeFullBleedBackground() -> some View {
        #if compiler(>=5.9)
        if #available(iOSApplicationExtension 17.0, *) {
            self.containerBackground(for: .widget) { AlaeBackground() }
        } else {
            self.background(AlaeBackground())
        }
        #else
        self.background(AlaeBackground())
        #endif
    }
}

// MARK: - Toile mise a l'echelle
// Les offset(x:y:) des deux vues sont cales en dur sur les toiles des mockups HTML :
// 158x158 pt pour le petit, 338x158 pt pour le moyen. Le widget reel est plus grand
// (ou plus petit) selon le modele d'iPhone. Sans mise a l'echelle, le texte de droite
// et du bas sort du cadre et se fait couper, et le cadre or ne suit plus les bords.
// On dessine donc a taille fixe, puis on met l'ensemble a l'echelle pour tenir
// exactement dans la place que le systeme accorde.
private struct AlaeScaledCanvas<Content: View>: View {
    let canvas: CGSize
    let alignment: Alignment
    let margin: CGFloat
    let content: Content
    init(_ canvas: CGSize, alignment: Alignment = .topLeading, margin: CGFloat = 10, @ViewBuilder content: () -> Content) {
        self.canvas = canvas
        self.alignment = alignment
        self.margin = margin
        self.content = content()
    }
    var body: some View {
        GeometryReader { geo in
            let avail = CGSize(width: max(1, geo.size.width - margin * 2),
                               height: max(1, geo.size.height - margin * 2))
            let s = min(avail.width / canvas.width, avail.height / canvas.height)
            content
                .frame(width: canvas.width, height: canvas.height, alignment: alignment)
                .scaleEffect(s, anchor: .topLeading)
                .offset(x: (geo.size.width  - canvas.width  * s) / 2,
                        y: (geo.size.height - canvas.height * s) / 2)
        }
    }
}

// MARK: - Vues
struct AlaeWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: AlaeEntry

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .overlay(GoldFrameView(scale: family == .systemSmall ? 0.45 : 0.7))
            .alaeFullBleedBackground()
            .widgetURL(URL(string: "alae://prayer"))
    }

    @ViewBuilder private var content: some View {
        switch family {
        case .systemSmall:  smallView
        default:            mediumView
        }
    }

    // — Petit : prochaine prière + heure + compte à rebours + dhikr —
    // Positionnement libre, calqué sur Apercu-Widget-Petit.html : chaque élément
    // a sa taille et son offset(x:y:) propres, sans arbitrage de place entre eux.
    private var smallView: some View {
// 158 x 169 : le dernier dhikr est pose a y=137 et mesure 32 pt, donc le contenu
// descend jusqu'a 169 et non 158. Declarer 158 faisait deborder le texte hors du
// cadre or. La marge de 12 pt tient le contenu a l'interieur du lisere.
        AlaeScaledCanvas(CGSize(width: 180, height: 180), alignment: .top, margin: 8) {
        ZStack(alignment: .top) {
            Text("آلَاء")
                .font(prayerNameFont(26))
                .foregroundStyle(shineGradient)
                .shadow(color: .black.opacity(0.8), radius: 3, y: 1)
                .frame(height: 30, alignment: .center)
                .offset(x: 0, y: 6)
            Text(entry.nextAr)
                .font(arefFont(32))
                .foregroundStyle(shineGradient)
                .shadow(color: .black.opacity(0.8), radius: 3, y: 1)
                .lineLimit(1).minimumScaleFactor(0.5)
                .frame(height: 34, alignment: .center)
                .offset(x: 0, y: 40)
            Text(entry.nextTime)
                .font(serifFont(52))
                .foregroundStyle(shineGradient)
                .shadow(color: .black.opacity(0.85), radius: 4, y: 1)
                .lineLimit(1).minimumScaleFactor(0.4)
                .frame(height: 52, alignment: .center)
                .offset(x: 0, y: 62)
            Text(countdownString(entry.nextDate))
                .font(serifFont(12))
                .foregroundStyle(legibleGold)
                .shadow(color: .black.opacity(0.8), radius: 2, y: 1)
                .lineLimit(1)
                .frame(height: 12, alignment: .center)
                .offset(x: 0, y: 118)
            Text(kDhikr1)
                .font(arFont(21))
                .foregroundStyle(legibleGold)
                .shadow(color: .black.opacity(0.9), radius: 3, y: 1)
                .shadow(color: .black.opacity(0.7), radius: 6)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: 178, height: 24, alignment: .center)
                .offset(x: 1, y: 132)
            Text(kDhikr2)
                .font(arFont(21))
                .foregroundStyle(legibleGold)
                .shadow(color: .black.opacity(0.9), radius: 3, y: 1)
                .shadow(color: .black.opacity(0.7), radius: 6)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: 178, height: 24, alignment: .center)
                .offset(x: 1, y: 154)
        }
        }
    }

    // — Moyen : prochaine prière (gauche) + liste du jour (droite) — calqué sur Apercu-Widget-ALAE.html (.medium)
    private var mediumView: some View {
// 338 x 172 : la date hijri (y=155, h=15) et le compteur de dhikr (y=157) descendent
// sous les 158 pt declares, comme la liste des six prieres. Meme cause, meme correction.
        AlaeScaledCanvas(CGSize(width: 419, height: 180), alignment: .topLeading, margin: 12) {
        ZStack(alignment: .topLeading) {
            Text(entry.city.isEmpty ? "آلَاء" : entry.city)
                .font(amiriRegularFont(16))
                .foregroundStyle(softShineGradient)
                .shadow(color: .black.opacity(0.8), radius: 2, y: 1)
                .lineLimit(1)
                .frame(height: 16, alignment: .top)
                .offset(x: 6, y: 4)
            Text(entry.nextAr)
                .font(arefFont(40))
                .foregroundStyle(shineGradient)
                .shadow(color: .black.opacity(0.9), radius: 3, y: 1)
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: 92, height: 46, alignment: .leading)
                .offset(x: 6, y: 20)
            Text(entry.nextFr)
                .font(serifFont(16, weight: .medium))
                .foregroundStyle(goldGradient)
                .shadow(color: .black.opacity(0.8), radius: 2, y: 1)
                .lineLimit(1)
                .frame(height: 16, alignment: .top)
                .offset(x: 6, y: 64)
            Text(entry.nextTime)
                .font(serifFont(46))
                .foregroundStyle(softShineGradient)
                .shadow(color: .black.opacity(0.85), radius: 4, y: 1)
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(height: 46, alignment: .top)
                .offset(x: 6, y: 78)
            Text(countdownString(entry.nextDate))
                .font(serifFont(14, weight: .medium))
                .foregroundStyle(legibleGold)
                .shadow(color: .black.opacity(0.8), radius: 2, y: 1)
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(height: 14, alignment: .top)
                .offset(x: 6, y: 124)
            Text(kDhikr1 + " " + kDhikr2)
                .font(arFont(20))
                .foregroundStyle(legibleGold)
                .shadow(color: .black.opacity(0.95), radius: 3, y: 1)
                .shadow(color: .black.opacity(0.7), radius: 6)
                .lineLimit(1).minimumScaleFactor(0.8)
                .frame(width: 268, height: 24, alignment: .leading)
                .offset(x: 6, y: 138)
            Text(entry.hijri)
                .font(arFont(18))
                .foregroundStyle(legibleGold)
                .shadow(color: .black.opacity(0.95), radius: 3, y: 1)
                .shadow(color: .black.opacity(0.7), radius: 6)
                .lineLimit(1).minimumScaleFactor(0.6)
                .environment(\.layoutDirection, .rightToLeft)
                .frame(height: 16, alignment: .top)
                .offset(x: 6, y: 163)
            HStack(spacing: 1.5) {
                Circle().fill(kGoldLt).frame(width: 3, height: 3)
                Circle().fill(kGoldLt).frame(width: 4.5, height: 4.5)
                Circle().fill(kGoldLt).frame(width: 3, height: 3)
                Text("\(entry.dhikrToday)")
                    .font(serifFont(16, weight: .bold))
                    .foregroundStyle(goldGradient)
            }
            .shadow(color: .black.opacity(0.6), radius: 1.5, y: 1)
            .offset(x: 200, y: 163)
            Text("مَوَاقيتُ الصَّلَاة")
                .font(arFont(16))
                .foregroundStyle(legibleGold)
                .lineLimit(1)
                .frame(width: 138, height: 16, alignment: .trailing)
                .offset(x: 275, y: 6)
            VStack(spacing: 2) {
                ForEach(Array(entry.all.enumerated()), id: \.offset) { _, p in
                    let isNext = (p.fr == entry.nextFr && p.time == entry.nextTime)
                    HStack(spacing: 6) {
                        Circle()
                            .fill(isNext ? AnyShapeStyle(goldGradient) : AnyShapeStyle(kGold))
                            .frame(width: 5, height: 5)
                        Text(p.fr)
                            .font(serifFont(17, weight: .medium))
                            .foregroundStyle(softShineGradient)
                            .lineLimit(1).minimumScaleFactor(0.55)
                        Spacer(minLength: 2)
                        Text(p.time)
                            .font(serifFont(17, weight: .medium))
                            .monospacedDigit()
                            .foregroundStyle(softShineGradient)
                            .lineLimit(1)
                            .frame(width: 46, alignment: .trailing)
                    }
                    .frame(width: 138, alignment: .leading)
                    .padding(.vertical, 0)
                    .background(
                        isNext
                        ? RoundedRectangle(cornerRadius: 9).fill(kGold.opacity(0.16))
                        : RoundedRectangle(cornerRadius: 9).fill(Color.clear)
                    )
                }
            }
            .offset(x: 275, y: 32)
        }
        }
    }
}

// MARK: - Fond widget (background classique, compatible iOS 16.1+ — pas de SDK iOS 17 disponible)
// Le fond/cadre dépasse légèrement (padding négatif) pour compenser les marges internes
// que le système ajoute par défaut sans contentMarginsDisabled (indisponible ici).
private struct WidgetBGModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.background(AlaeBackground())
    }
}

// MARK: - Ecran verrouille (30/11)
// Petits widgets : iOS impose ses teintes. Rien de la section protegee de l'app n'est lu ici.
struct AlaeVerrouEntry: TimelineEntry {
    let date: Date
    let ville: String
    let actuelle: PrayerItem?
    let suivante: PrayerItem?
    let cible: PrayerItem?      // borne visee par le cercle
    let precedente: Date        // borne de depart du cercle
    let jeune: String?          // "iftar" ou "sahour" pendant le Ramadan
    let juz: Int
    let lang: String
    var joursAvantRamadan: Int = 0   // 12/12 : > 0 avant le Ramadan -> compte a rebours (ALAE)
    var juzCycle: Int = 0            // 12/12 : juz de la khatma en cours
}

enum AlaeVerrouData {
    static func entries(now: Date = Date()) -> [AlaeVerrouEntry] {
        let ud = UserDefaults(suiteName: kAppGroup)
        let jour = (ud?.dictionary(forKey: "prayerTimings") as? [String: String]) ?? [:]
        let parJour = (ud?.dictionary(forKey: "prayerDays") as? [String: [String: String]]) ?? [:]
        let lang = ud?.string(forKey: "alaeLangue") ?? "fr"
        let ville = ud?.string(forKey: "prayerCity") ?? ""
        let juz = ud?.integer(forKey: "ramadanJuz") ?? 0
        let juzCycle = ud?.integer(forKey: "alaeJuzCycle") ?? 0
        let longueur = ud?.integer(forKey: "ramadanLongueur") ?? 30

        let cal = Calendar(identifier: .gregorian)
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = cal
        f.dateFormat = "yyyy-MM-dd"
        let debut = f.date(from: ud?.string(forKey: "ramadanDebut") ?? "")
        let cle = DateFormatter()
        cle.locale = f.locale
        cle.calendar = cal
        cle.dateFormat = "dd-MM-yyyy"

        // Prieres d'hier a apres-demain.
        var liste: [(index: Int, item: PrayerItem)] = []
        let aujourdhui = cal.startOfDay(for: now)
        for decalage in -1...2 {
            guard let d = cal.date(byAdding: .day, value: decalage, to: aujourdhui) else { continue }
            let t = parJour[cle.string(from: d)] ?? jour
            for (i, k) in kPrayerKeys.enumerated() {
                let p = (t[k] ?? "").prefix(5).split(separator: ":")
                guard p.count == 2, let h = Int(p[0]), let m = Int(p[1]),
                      let quand = cal.date(bySettingHour: h, minute: m, second: 0, of: d) else { continue }
                liste.append((i, PrayerItem(fr: kPrayerFr[i], ar: kPrayerAr[i],
                                            time: String(format: "%02d:%02d", h, m), date: quand)))
            }
        }

        func entree(_ moment: Date) -> AlaeVerrouEntry {
            let actuelle = liste.last(where: { $0.item.date <= moment })
            let suivante = liste.first(where: { $0.item.date > moment })
            var jeune: String? = nil
            var cible = suivante?.item
            var depart = actuelle?.item.date ?? moment
            if let debut = debut {
                // Prochain Fajr (fin du sahour) ou Maghrib (iftar) d'un jour de Ramadan.
                let bornes = liste.filter { $0.index == 0 || $0.index == 4 }
                if let b = bornes.first(where: { $0.item.date > moment }) {
                    let rang = (cal.dateComponents([.day], from: debut,
                                                   to: cal.startOfDay(for: b.item.date)).day ?? -99) + 1
                    let veille = rang == 1 && b.index == 0
                    let hier = cal.date(byAdding: .hour, value: -20, to: b.item.date) ?? moment
                    if rang >= 1 && rang <= longueur && b.item.date.timeIntervalSince(moment) < 20 * 3600 {
                        // la veille du 1er jour, le sahour ne commence qu'apres le Maghrib
                        let apresMaghrib = (actuelle?.index ?? 0) >= 4
                        if !veille || apresMaghrib {
                            jeune = b.index == 0 ? "sahour" : "iftar"
                            cible = b.item
                            depart = bornes.last(where: { $0.item.date <= moment && $0.item.date > hier })?.item.date ?? moment
                        }
                    }
                }
            }
            var jours = 0
            if let debut = debut {
                let j = cal.dateComponents([.day], from: cal.startOfDay(for: moment), to: cal.startOfDay(for: debut)).day ?? 0
                if j > 0 { jours = j }
            }
            return AlaeVerrouEntry(date: moment, ville: ville, actuelle: actuelle?.item,
                                   suivante: suivante?.item, cible: cible,
                                   precedente: depart, jeune: jeune, juz: juz, lang: lang,
                                   joursAvantRamadan: jours, juzCycle: juzCycle)
        }

        // Une entree a chaque priere : le widget change seul, sans ouvrir l'app.
        let limite = now.addingTimeInterval(36 * 3600)
        let moments = [now] + liste.map { $0.item.date.addingTimeInterval(1) }.filter { $0 > now && $0 < limite }
        return moments.map(entree)
    }
}

struct AlaeVerrouProvider: TimelineProvider {
    func placeholder(in context: Context) -> AlaeVerrouEntry { AlaeVerrouData.entries()[0] }
    func getSnapshot(in context: Context, completion: @escaping (AlaeVerrouEntry) -> Void) {
        completion(AlaeVerrouData.entries()[0])
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<AlaeVerrouEntry>) -> Void) {
        let e = AlaeVerrouData.entries()
        let policy: TimelineReloadPolicy = e.count > 1 ? .atEnd : .after(Date().addingTimeInterval(3600))
        completion(Timeline(entries: e, policy: policy))
    }
}

// Nom sous le cercle : iftar / sahour pendant le Ramadan, sinon la priere visee.
private func nomVerrou(_ p: PrayerItem, _ lang: String) -> String {
    if lang == "ar" { return p.ar }
    let noms = ["Fajr", "Chourouk", "Dohr", "Asr", "Maghrib", "Isha"]
    guard let i = kPrayerFr.firstIndex(of: p.fr) else { return p.fr }
    return noms[i]
}

private func nomCercle(_ e: AlaeVerrouEntry, _ p: PrayerItem) -> String {
    let noms: [String: [String: String]] = [
        "iftar": ["fr": "IFTAR", "en": "IFTAR", "tur": "İFTAR", "ind": "BUKA", "ar": "الإفطار"],
        "sahour": ["fr": "SAHOUR", "en": "SUHOOR", "tur": "SAHUR", "ind": "SAHUR", "ar": "السحور"]]
    if let j = e.jeune { return noms[j]?[e.lang] ?? noms[j]?["fr"] ?? "" }
    return nomVerrou(p, e.lang)
}

private extension View {
    @ViewBuilder func alaeFondVerrou() -> some View {
        #if compiler(>=5.9)
        if #available(iOSApplicationExtension 17.0, *) {
            self.containerBackground(for: .widget) { Color.clear }
        } else {
            self
        }
        #else
        self
        #endif
    }
}

struct AlaeVerrouPriereView: View {
    let e: AlaeVerrouEntry
    private func enCours(_ n: String) -> String {
        switch e.lang {
        case "en": return "\(n) now"
        case "tur": return "\(n) vakti"
        case "ind": return "Waktu \(n)"
        case "ar": return "الآن: \(n)"
        default: return "\(n) en cours"
        }
    }
    private func aVenir(_ n: String, _ h: String) -> String {
        switch e.lang {
        case "en": return "\(n) at \(h)"
        case "tur": return "\(n) · \(h)"
        case "ind": return "\(n) pukul \(h)"
        case "ar": return "\(n) · \(h)"
        default: return "\(n) à \(h)"
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(e.ville.isEmpty ? "ALAE" : "ALAE · \(e.ville.uppercased())").font(.caption2).opacity(0.75)
            if let s = e.suivante {
                // Le lever du soleil n'est pas une priere : pas de « en cours » a ce moment-la.
                if let a = e.actuelle, a.fr != kPrayerFr[1] {
                    Text(enCours(nomVerrou(a, e.lang))).font(.headline)
                }
                Text(aVenir(nomVerrou(s, e.lang), s.time)).font(.caption).widgetAccentable()
            } else {
                Text("ALAE").font(.headline)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .alaeFondVerrou()
    }
}

struct AlaeVerrouIftarView: View {
    let e: AlaeVerrouEntry
    var body: some View {
        Group {
            if let c = e.cible, c.date > e.date {
                ZStack {
                    ProgressView(timerInterval: min(e.precedente, e.date)...c.date, countsDown: true,
                                 label: { EmptyView() }, currentValueLabel: { EmptyView() })
                        .progressViewStyle(.circular)
                    VStack(spacing: 0) {
                        Text(timerInterval: e.date...c.date, countsDown: true)
                            .font(.system(size: 13, weight: .bold).monospacedDigit())
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.5)
                        Text(nomCercle(e, c)).font(.system(size: 8, weight: .semibold)).minimumScaleFactor(0.6)
                    }
                    .lineLimit(1)
                    .padding(.horizontal, 7)
                }
            } else {
                Text("ALAE").font(.caption2)
            }
        }
        .alaeFondVerrou()
    }
}

struct AlaeVerrouCoranView: View {
    let e: AlaeVerrouEntry
    /// 12/12 : « jours » avant le Ramadan, dans la langue de l'app (ALAE).
    private var motJours: String {
        switch e.lang {
        case "en": return "DAYS"
        case "tur": return "GÜN"
        case "ind": return "HARI"
        case "ar": return "يوم"
        default: return "JOURS"
        }
    }
    var body: some View {
        if e.joursAvantRamadan > 0 {
            // Avant le Ramadan : les jours restants au centre ; l'anneau = la khatma en cours (pages lues dans l'app).
            Gauge(value: Double(max(0, min(30, e.juzCycle))), in: 0...30) {
                Text(motJours)
            } currentValueLabel: {
                Text("\(e.joursAvantRamadan)")
            }
            .gaugeStyle(.accessoryCircular)
            .alaeFondVerrou()
        } else {
            Gauge(value: Double(max(0, min(30, e.juz))), in: 0...30) {
                Text("JUZ")
            } currentValueLabel: {
                Text("\(e.juz)")
            }
            .gaugeStyle(.accessoryCircular)
            .alaeFondVerrou()
        }
    }
}

struct AlaeVerrouPriere: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AlaeVerrouPriere", provider: AlaeVerrouProvider()) { AlaeVerrouPriereView(e: $0) }
            .configurationDisplayName("Prières — آلاء")
            .description("La prière en cours et la suivante.")
            .supportedFamilies([.accessoryRectangular])
    }
}

struct AlaeVerrouIftar: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AlaeVerrouIftar", provider: AlaeVerrouProvider()) { AlaeVerrouIftarView(e: $0) }
            .configurationDisplayName("Iftar / Sahour — آلاء")
            .description("Compte à rebours ; hors Ramadan, la prochaine prière.")
            .supportedFamilies([.accessoryCircular])
    }
}

struct AlaeVerrouCoran: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AlaeVerrouCoran", provider: AlaeVerrouProvider()) { AlaeVerrouCoranView(e: $0) }
            .configurationDisplayName("Coran — آلاء")
            .description("Jours avant le Ramadan, puis les juz lus pendant le Ramadan.")
            .supportedFamilies([.accessoryCircular])
    }
}

// MARK: - Compte a rebours en direct
private let kMiel = Color(red: 0.929, green: 0.784, blue: 0.573)
private let kMielClair = Color(red: 0.969, green: 0.894, blue: 0.784)
private let kCaramel = Color(red: 0.714, green: 0.498, blue: 0.306)

/* 12/12 : carte validee par ALAE — lanterne et dattes posees sur la barre, « Iftar a 18:08 » / DANS / compte a rebours
   a droite, logo آلاء en haut a droite ; DANS, le logo et la barre en or ; fond : mosquee Hassan II, un angle par theme.
   Hauteur gardee sous 160 pt (limite d'Apple pour l'ecran verrouille). */
private let kOrDegrade = LinearGradient(
    stops: [
        .init(color: Color(red: 0.431, green: 0.259, blue: 0.063), location: 0.00),
        .init(color: Color(red: 0.725, green: 0.478, blue: 0.173), location: 0.12),
        .init(color: Color(red: 1.000, green: 0.902, blue: 0.659), location: 0.24),
        .init(color: Color(red: 0.831, green: 0.604, blue: 0.227), location: 0.36),
        .init(color: Color(red: 0.541, green: 0.353, blue: 0.110), location: 0.48),
        .init(color: Color(red: 0.914, green: 0.706, blue: 0.361), location: 0.60),
        .init(color: Color(red: 1.000, green: 0.949, blue: 0.784), location: 0.70),
        .init(color: Color(red: 0.761, green: 0.522, blue: 0.184), location: 0.82),
        .init(color: Color(red: 0.478, green: 0.290, blue: 0.071), location: 1.00)],
    startPoint: .topLeading, endPoint: .bottomTrailing)
private let kOrBarre = Color(red: 0.914, green: 0.706, blue: 0.361)

/// 12/12 : chaque theme a sa photo de la mosquee Hassan II (angle different) ; gold et themes retires = Istabraq.
private func alaeFondDirect(_ theme: String?) -> String {
    switch theme ?? "" {
    case "abqari", "mudhamma", "akmam", "nuit", "amouage": return "AlaeFond_" + (theme ?? "")
    default: return "AlaeDirectFond"
    }
}

/// « Iftar à 18:08 » -> (« Iftar à », « 18:08 ») : l'heure est ecrite dans la police des chiffres.
private func alaeDecoupeHeure(_ s: String) -> (String, String) {
    guard let r = s.range(of: "[0-9]{1,2}:[0-9]{2}", options: .regularExpression) else { return (s, "") }
    let avant = String(s[s.startIndex..<r.lowerBound])
    let apres = String(s[r.upperBound...])
    return (avant, String(s[r]) + apres)
}

struct AlaeDirectView: View {
    let etat: AlaeRamadanAttributes.ContentState
    var body: some View {
        let morceaux = alaeDecoupeHeure(etat.heure)
        VStack(spacing: 5) {
            HStack(alignment: .bottom, spacing: 6) {
                Image("AlaeLanterne").resizable().scaledToFit()
                    .frame(width: 84)
                    .shadow(color: .black.opacity(0.75), radius: 4, x: 0, y: 3)
                    .padding(.bottom, -9)   // posee sur la barre
                    .padding(.leading, -10) // 12/12 : un peu plus a gauche, pour ne pas cacher la mosquee
                    .zIndex(1)
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 0) {
                    Text("آلَاءِ").font(amiriRegularFont(30))
                        .foregroundStyle(kOrDegrade)
                        .shadow(color: Color(red: 0.91, green: 0.65, blue: 0.29).opacity(0.35), radius: 4)
                        .padding(.bottom, -4)
                    (Text(morceaux.0).font(.system(size: 18)).foregroundColor(kMielClair.opacity(0.85))
                     + Text(morceaux.1).font(serifFont(23)).foregroundColor(kMielClair))
                        .lineLimit(1).minimumScaleFactor(0.7)
                    Text(etat.titre.uppercased())
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(kOrDegrade)
                        .padding(.top, 2)
                        .padding(.bottom, -6)
                    Text(timerInterval: etat.debut...etat.fin, countsDown: true)
                        .font(serifFont(44)).monospacedDigit()
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 200, alignment: .trailing)
                        .foregroundColor(kMielClair)
                }
            }
            ProgressView(timerInterval: etat.debut...etat.fin, countsDown: false,
                         label: { EmptyView() }, currentValueLabel: { EmptyView() })
                .tint(kOrBarre)
                .shadow(color: kOrBarre.opacity(0.55), radius: 3)   // 12/12 : leger halo dore fixe (ALAE)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .background(
            // 12/12 : mosquee Hassan II la nuit, un angle par theme (images de ALAE), deja assombries a droite pour le texte
            Image(alaeFondDirect(etat.theme)).resizable().scaledToFill()
        )
        .clipped()
    }
}

struct AlaeRamadanDirect: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AlaeRamadanAttributes.self) { context in
            AlaeDirectView(etat: context.state)
                .activityBackgroundTint(Color.black)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("آلَاءِ").font(amiriRegularFont(18)).foregroundColor(kMiel)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.heure).font(.caption2).foregroundColor(kMielClair)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text(context.state.titre).font(.caption).foregroundColor(kMiel)
                        Spacer()
                        Text(timerInterval: context.state.debut...context.state.fin, countsDown: true)
                            .font(.title2.monospacedDigit()).multilineTextAlignment(.trailing)
                            .frame(maxWidth: 130, alignment: .trailing)
                    }
                }
            } compactLeading: {
                Image(systemName: "moon.fill").foregroundColor(kMiel)
            } compactTrailing: {
                Text(timerInterval: context.state.debut...context.state.fin, countsDown: true)
                    .monospacedDigit().frame(width: 58).foregroundColor(kMiel)
            } minimal: {
                Image(systemName: "moon.fill").foregroundColor(kMiel)
            }
        }
    }
}

// MARK: - Widget
// Deux structures pour un seul widget rendu : contentMarginsDisabled() n'existe
// qu'a partir d'iOS 17, et le calage valide en depend (sans lui la place tombe
// de 146 a 114 pt et AlaeScaledCanvas reduit tout a 0,63 au lieu de 0,81, cadre
// compris). WidgetBundleBuilder refusant `if #available`, la selection se fait
// par @available sur le bundle lui-meme, pas dans son corps.
struct ALAEWidget: Widget {
    let kind = "ALAEWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AlaeProvider()) { entry in
            AlaeWidgetView(entry: entry)
        }
        .configurationDisplayName("Prière — آلاء")
        .description("La prochaine prière, son heure et le compte à rebours.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// `contentMarginsDisabled()` n'existe pas dans le SDK iOS 16 : @available ne suffit
// pas, le symbole est absent a la COMPILATION. D'ou le garde-fou `#if compiler(>=5.9)`
// (Swift 5.9 = Xcode 15 = premier SDK iOS 17). Xcode ancien en local -> ce bloc est
// ignore et l'extension compile ; Codemagic (`xcode: latest`) le compile et garde le
// calage flush. Ne pas retirer ce garde-fou.
#if compiler(>=5.9)
@available(iOSApplicationExtension 17.0, *)
struct ALAEWidgetFlush: Widget {
    let kind = "ALAEWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AlaeProvider()) { entry in
            AlaeWidgetView(entry: entry)
        }
        .configurationDisplayName("Prière — آلاء")
        .description("La prochaine prière, son heure et le compte à rebours.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

@available(iOSApplicationExtension 17.0, *)
struct ALAEWidgetBundleModern: WidgetBundle {
    var body: some Widget {
        ALAEWidgetFlush()
        AlaeVerrouPriere()
        AlaeVerrouIftar()
        AlaeVerrouCoran()
        AlaeRamadanDirect()
    }
}
#endif

struct ALAEWidgetBundleLegacy: WidgetBundle {
    var body: some Widget {
        ALAEWidget()
        AlaeVerrouPriere()
        AlaeVerrouIftar()
        AlaeVerrouCoran()
        AlaeRamadanDirect()
    }
}

// Point d'entree : une fonction main() classique, pas @main sur un WidgetBundle.
// C'est le seul endroit ou `if #available` est legal, puisqu'on est dans du code
// imperatif et non dans un result builder.
@main
struct ALAEWidgetEntryPoint {
    static func main() {
        #if compiler(>=5.9)
        if #available(iOSApplicationExtension 17.0, *) {
            ALAEWidgetBundleModern.main()
        } else {
            ALAEWidgetBundleLegacy.main()
        }
        #else
        ALAEWidgetBundleLegacy.main()
        #endif
    }
}
