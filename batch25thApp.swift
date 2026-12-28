//
//  batch25thApp.swift
//  batch25th
//
//  Created by Student on 22/12/26.
//

import SwiftData
import SwiftUI

@main
struct batch25thApp: App {
    @State private var progressStore = ProgressStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(progressStore)
        }
        .modelContainer(for: UserAccount.self)
    }
}
