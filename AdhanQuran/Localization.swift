import Foundation
import SwiftUI

/// Langue de l'interface choisie dans les réglages : العربية ou Français.
/// Sauvegardée dans UserDefaults ("appLanguage"), appliquée tout de suite.
/// Le contenu religieux (Coran, hadiths, adhkar) reste en arabe.
enum AppLanguage: String, CaseIterable, Identifiable {
    case arabic = "ar"
    case french = "fr"
    var id: String { rawValue }
    var label: String {
        switch self {
        case .arabic: return "العربية"
        case .french: return "Français"
        }
    }
    var layoutDirection: LayoutDirection {
        self == .arabic ? .rightToLeft : .leftToRight
    }
    var locale: Locale { Locale(identifier: rawValue) }
}

/// Textes d'interface dans les deux langues.
/// Chaque vue déclare `@AppStorage("appLanguage")` pour se rafraîchir
/// immédiatement quand la langue change.
enum L {
    static var language: AppLanguage {
        AppLanguage(rawValue: UserDefaults.standard.string(forKey: "appLanguage") ?? "ar")
            ?? .arabic
    }
    static var isFrench: Bool { language == .french }

    /// Texte d'interface : arabe ou français selon le choix.
    static func t(_ arabic: String, _ french: String) -> String {
        isFrench ? french : arabic
    }

    /// Nom d'une prière selon la langue (id Aladhan : Fajr, Sunrise...).
    static func prayerName(id: String, nameAr: String) -> String {
        guard isFrench else { return nameAr }
        switch id {
        case "Fajr": return "Fajr"
        case "Sunrise": return "Chourouk"
        case "Dhuhr": return "Dhuhr"
        case "Asr": return "Asr"
        case "Maghrib": return "Maghrib"
        case "Isha": return "Isha"
        default: return nameAr
        }
    }
}

extension PrayerTime {
    /// Nom affiché selon la langue d'interface.
    var name: String { L.prayerName(id: id, nameAr: nameAr) }
}

extension CalculationMethod {
    var name: String {
        guard L.isFrench else { return nameAr }
        switch id {
        case 12: return "France (UOIF)"
        case 3: return "Ligue islamique mondiale"
        case 4: return "Umm Al-Qura - La Mecque"
        case 5: return "Autorité égyptienne"
        case 2: return "Amérique du Nord ISNA"
        case 1: return "Karachi"
        case 13: return "Turquie (Diyanet)"
        case 14: return "Russie"
        case 15: return "Comité d'observation du croissant"
        case 16: return "Dubaï"
        case 17: return "Malaisie"
        case 18: return "Tunisie"
        case 19: return "Algérie"
        case 20: return "Indonésie"
        case 21: return "Maroc"
        case 22: return "Portugal"
        case 23: return "Jordanie"
        default: return nameAr
        }
    }
}

extension Reciter {
    var name: String {
        guard L.isFrench else { return nameAr }
        switch id {
        case "ar.alafasy": return "Mishary Rachid Alafasy"
        case "ar.abdulbasitmurattal": return "Abdul Basit Abdus Samad (murattal)"
        case "ar.husary": return "Mahmoud Khalil Al-Husary"
        case "ar.minshawi": return "Mohamed Siddiq Al-Minshawi"
        case "ar.mahermuaiqly": return "Maher Al-Muaiqly"
        case "ar.shaatree": return "Abu Bakr Al-Shatri"
        case "ar.abdullahbasfar": return "Abdullah Basfar"
        case "ar.hudhaify": return "Ali Al-Hudhaify"
        case "ar.ahmedajamy": return "Ahmed Ibn Ali Al-Ajamy"
        case "ar.muhammadjibreel": return "Mohamed Jibreel"
        case "ar.abdurrahmaansudais": return "Abdurrahman As-Sudais"
        case "ar.saoodshuraym": return "Saoud Ibn Ibrahim Ach-Churaym"
        case "ar.abdulsamad": return "Abdul Basit Abdus Samad (mujawwad)"
        case "ar.husarymujawwad": return "Mahmoud Khalil Al-Husary (mujawwad)"
        case "ar.hanirifai": return "Hani Ar-Rifai"
        case "ar.muhammadayyoub": return "Mohamed Ayyoub"
        case "ar.ibrahimakhbar": return "Ibrahim Al-Akhdar"
        case "ar.aymanswoaid": return "Ayman Rouchdi Souwayd"
        case "ar.parhizgar": return "Shahriar Parhizgar"
        default: return nameAr
        }
    }
}

extension HadithCollection {
    var title: String {
        guard L.isFrench else { return titleAr }
        switch id {
        case "bukhari": return "Sahih Al-Bukhari"
        case "muslim": return "Sahih Muslim"
        case "abudawud": return "Sunan Abi Dawud"
        case "tirmidhi": return "Jami At-Tirmidhi"
        case "nasai": return "Sunan An-Nasa'i"
        case "ibnmajah": return "Sunan Ibn Majah"
        case "malik": return "Muwatta Malik"
        case "ahmed": return "Musnad Ahmad"
        case "darimi": return "Sunan Ad-Darimi"
        case "riyad": return "Riyad As-Salihin"
        case "shamail": return "Ach-Chama'il Al-Muhammadiya"
        case "bulugh": return "Bulugh Al-Maram"
        case "adab": return "Al-Adab Al-Mufrad"
        case "mishkat": return "Mishkat Al-Masabih"
        case "nawawi40": return "Les 40 hadiths An-Nawawi"
        case "qudsi40": return "Les 40 hadiths Qudsi"
        case "dehlawi40": return "Les 40 hadiths Shah Waliullah"
        default: return titleAr
        }
    }
    var author: String {
        guard L.isFrench else { return authorAr }
        switch id {
        case "bukhari", "adab": return "Imam Muhammad Ibn Ismaïl Al-Bukhari"
        case "muslim": return "Imam Muslim Ibn Al-Hajjaj"
        case "abudawud": return "Imam Abu Dawud As-Sijistani"
        case "tirmidhi", "shamail": return "Imam Muhammad Ibn Issa At-Tirmidhi"
        case "nasai": return "Imam Ahmad Ibn Chouayb An-Nasa'i"
        case "ibnmajah": return "Imam Muhammad Ibn Yazid Ibn Majah"
        case "malik": return "Imam Malik Ibn Anas"
        case "ahmed": return "Imam Ahmad Ibn Hanbal"
        case "darimi": return "Imam Abdullah Ibn Abdurrahman Ad-Darimi"
        case "riyad", "nawawi40": return "Imam Yahya Ibn Charaf An-Nawawi"
        case "bulugh": return "Hafiz Ibn Hajar Al-Asqalani"
        case "mishkat": return "Imam Muhammad Ibn Abdullah At-Tabrizi"
        case "qudsi40": return "Hadiths qudsi choisis"
        case "dehlawi40": return "Shah Waliullah Ad-Dahlawi"
        default: return authorAr
        }
    }
}

extension AppearanceMode {
    var name: String {
        guard L.isFrench else { return nameAr }
        switch self {
        case .auto: return "Automatique (selon l'appareil)"
        case .light: return "Mode clair"
        case .dark: return "Mode sombre"
        }
    }
}

extension TextSizeChoice {
    var name: String {
        guard L.isFrench else { return nameAr }
        switch self {
        case .small: return "Petit"
        case .normal: return "Normal"
        case .large: return "Grand"
        case .extraLarge: return "Très grand"
        }
    }
}

extension AudioPlayerManager.Muezzin {
    var name: String {
        guard L.isFrench else { return nameAr }
        if url.hasSuffix("a9.mp3") { return "Mishary Rachid Alafasy" }
        if url.hasSuffix("a1.mp3") { return "Ahmed Al-Nufais" }
        if url.hasSuffix("a2.mp3") { return "Hafiz Mustafa Ozcan - Turquie" }
        if url.hasSuffix("a4.mp3") { return "Mishary Rachid Alafasy - Dubaï TV" }
        if url.hasSuffix("a7.mp3") { return "Mishary Rachid Alafasy - autre enregistrement" }
        if url.contains("mansour") { return "Mansour Az-Zahrani" }
        if url.contains("mecca1") { return "Adhan du Haram de La Mecque 1" }
        if url.contains("mecca2") { return "Adhan du Haram de La Mecque 2" }
        if url.contains("medina") { return "Adhan de Médine" }
        if url.contains("qatami") { return "Nasser Al-Qatami" }
        if url.contains("refat") { return "Mohamed Rifaat" }
        if url.contains("aqsa") { return "Adhan de la mosquée Al-Aqsa" }
        if url.contains("surayhi") { return "Abdul Majid As-Surayhi" }
        return nameAr
    }
    var source: String { sourceAr }
}
