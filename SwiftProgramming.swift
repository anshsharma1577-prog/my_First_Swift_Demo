//
//  SwiftProgramming.swift
//  batch25th
//
//  Created by Student on 24/12/26.
//

import SwiftUI

struct SwiftProgramming: View {
    var body: some View {
        CourseDetailView(course: CourseCatalog.swiftCourse)
    }
}

#Preview {
    NavigationStack {
        SwiftProgramming()
            .navigationDestination(for: LessonRoute.self) { route in
                LessonDetailView(course: route.course, lesson: route.lesson)
            }
    }
    .environment(ProgressStore())
}
