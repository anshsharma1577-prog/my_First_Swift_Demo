//
//  HomePage.swift
//  batch25th
//
//  Created by Student on 24/12/26.
//

import SwiftUI

struct HomePage: View {
    @Environment(ProgressStore.self) private var progressStore

    var userEmail: String = "ansh@gmail.com"
    var userName: String = ""
    var onSignOut: (() -> Void)? = nil

    @State private var searchText: String = ""
    @State private var showSignOutConfirmation: Bool = false

    private let courses = CourseCatalog.allCourses

    private var learnerName: String {
        let trimmedName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty {
            return trimmedName
        }
        let prefix = userEmail.split(separator: "@").first.map(String.init) ?? "Learner"
        return prefix.capitalized
    }

    private var filteredCourses: [Course] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return courses }
        return courses.filter { course in
            course.title.localizedCaseInsensitiveContains(query)
                || course.subtitle.localizedCaseInsensitiveContains(query)
                || course.allLessons.contains { $0.title.localizedCaseInsensitiveContains(query) }
        }
    }

    private var matchingLessons: [(course: Course, lesson: Lesson)] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }
        return courses.flatMap { course in
            course.allLessons
                .filter {
                    $0.title.localizedCaseInsensitiveContains(query)
                        || $0.summary.localizedCaseInsensitiveContains(query)
                }
                .map { (course, $0) }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                overallProgressCard

                // Courses section
                VStack(alignment: .leading, spacing: 14) {
                    Text(searchText.isEmpty ? "Your Courses" : "Matching Courses")
                        .font(.title3.weight(.bold))

                    if filteredCourses.isEmpty && matchingLessons.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                            .padding(.vertical, 24)
                    } else {
                        ForEach(filteredCourses) { course in
                            NavigationLink(value: course) {
                                CourseCardView(
                                    course: course,
                                    completedCount: progressStore.completedCount(in: course),
                                    fraction: progressStore.completionFraction(for: course)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                // Matching lessons during search
                if !matchingLessons.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Matching Lessons")
                            .font(.title3.weight(.bold))

                        ForEach(matchingLessons, id: \.lesson.id) { item in
                            NavigationLink(value: LessonRoute(course: item.course, lesson: item.lesson)) {
                                HStack(spacing: 12) {
                                    Image(systemName: progressStore.isCompleted(item.lesson.id) ? "checkmark.circle.fill" : "book.pages.fill")
                                        .foregroundStyle(progressStore.isCompleted(item.lesson.id) ? .green : item.course.theme.accentColor)
                                        .font(.title3)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("\(item.lesson.number) \(item.lesson.title)")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(.primary)
                                        Text(item.course.title)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(14)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(.rect(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Hi, \(learnerName)")
        .searchable(text: $searchText, prompt: "Search courses or lessons")
        .toolbar {
            if onSignOut != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSignOutConfirmation = true
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                    }
                    .accessibilityLabel("Sign Out")
                }
            }
        }
        .confirmationDialog("Sign out of CodeVerse?", isPresented: $showSignOutConfirmation, titleVisibility: .visible) {
            Button("Sign Out", role: .destructive) {
                onSignOut?()
            }
            Button("Cancel", role: .cancel) {}
        }
        .navigationDestination(for: Course.self) { course in
            CourseDetailView(course: course)
        }
        .navigationDestination(for: LessonRoute.self) { route in
            LessonDetailView(course: route.course, lesson: route.lesson)
        }
    }

    private var overallProgressCard: some View {
        let completed = progressStore.totalCompleted(across: courses)
        let total = progressStore.totalLessons(across: courses)
        let fraction = total > 0 ? Double(completed) / Double(total) : 0
        let percent = Int((fraction * 100).rounded())

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("CodeVerse Progress")
                        .font(.headline)
                    Text(completed == 0
                         ? "Pick a course below to start your first lesson."
                         : "\(completed) of \(total) lessons completed across \(courses.count) courses")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("\(percent)%")
                    .font(.title2.weight(.bold).monospacedDigit())
                    .foregroundStyle(.blue)
            }

            ProgressView(value: fraction)
                .tint(.blue)
        }
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(.rect(cornerRadius: 20))
    }
}

struct LessonRoute: Hashable {
    let course: Course
    let lesson: Lesson
}

private struct CourseCardView: View {
    let course: Course
    let completedCount: Int
    let fraction: Double

    var body: some View {
        HStack(spacing: 16) {
            Image(course.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 72, height: 72)
                .padding(10)
                .background(.ultraThinMaterial)
                .clipShape(.rect(cornerRadius: 18))

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(course.title)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                Text(course.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    Label("\(course.units.count) units", systemImage: "folder.fill")
                    Label("\(course.totalLessonCount) lessons", systemImage: "doc.text.fill")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 4) {
                    ProgressView(value: fraction)
                        .tint(course.theme.accentColor)

                    Text("\(completedCount)/\(course.totalLessonCount) completed")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(course.theme.accentColor)
                }
                .padding(.top, 2)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(course.theme.softBackground)
        .clipShape(.rect(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(course.theme.accentColor.opacity(0.22), lineWidth: 1)
        }
    }
}

#Preview {
    NavigationStack {
        HomePage()
    }
    .environment(ProgressStore())
}
