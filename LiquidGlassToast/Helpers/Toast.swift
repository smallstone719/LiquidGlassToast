//
//  Toast.swift
//  LiquidGlassToast
//
//  Created by Nguyen Trong Thach on 3/5/26.
//

import SwiftUI

// MARK: - Toast Model

struct Toast: Identifiable {
    let id: String
    var title: String
    var duration: CGFloat
    var placementOffset: CGFloat
    var transitionOffset: CGFloat
    var symbol: String?
    var actionTitle: String?
    var actionTint: Color
    var action: (() -> Bool)?

    init(
        id: String = UUID().uuidString,
        title: String,
        duration: CGFloat,
        placementOffset: CGFloat = 0,
        transitionOffset: CGFloat = 100,
        symbol: String? = nil,
        actionTitle: String? = nil,
        actionTint: Color = .accentColor,
        action: (() -> Bool)? = nil
    ) {
        self.id = id
        self.title = title
        self.duration = duration
        self.placementOffset = placementOffset
        self.transitionOffset = transitionOffset
        self.symbol = symbol
        self.actionTitle = actionTitle
        self.actionTint = actionTint
        self.action = action
    }
}

// MARK: - Environment Keys

extension EnvironmentValues {
    @Entry var showToast: (Toast) -> Void = { _ in }
    @Entry var dismissToast: () -> Void = {}
}

// MARK: - Toast Root View

struct ToastRootView<Content: View>: View {

    @ViewBuilder var content: Content

    @State private var activeToast: Toast?
    @State private var dismissWorkItem: DispatchWorkItem?

    private let spring: Animation = .interpolatingSpring(
        duration: 0.35,
        bounce: 0,
        initialVelocity: 0
    )

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                toastOverlay
            }
            .environment(\.showToast, show)
            .environment(\.dismissToast, dismiss)
    }

    // MARK: - Subviews

    private var toastOverlay: some View {
        GlassEffectContainer(spacing: 10) {
            if let toast = activeToast {
                toastBanner(toast)
            }
        }
        .opacity(activeToast == nil ? 0 : 1)
    }

    @ViewBuilder
    private func toastBanner(_ toast: Toast) -> some View {
        HStack(spacing: 10) {
            toastSymbol(toast)
            toastTitle(toast)
            Spacer(minLength: 0)
            toastAction(toast)
        }
        .padding(.horizontal, 18)
        .frame(height: 50)
        .clipShape(.capsule)
        .contentShape(.capsule)
        .glassEffect(.regular, in: .capsule)
        .padding(.horizontal, 15)
        .offset(y: toast.placementOffset)
        .gesture(swipeToDismissGesture)
        .transition(.offset(y: toast.transitionOffset))
    }

    @ViewBuilder
    private func toastSymbol(_ toast: Toast) -> some View {
        if let symbol = toast.symbol {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Color.primary)
                .transition(.identity)
        }
    }

    private func toastTitle(_ toast: Toast) -> some View {
        Text(toast.title)
            .font(.body)
            .lineLimit(1)
    }

    @ViewBuilder
    private func toastAction(_ toast: Toast) -> some View {
        if let title = toast.actionTitle, let action = toast.action {
            Button {
                if action() { dismiss() }
            } label: {
                Text(title)
                    .foregroundStyle(toast.actionTint)
            }
            .transition(.identity)
        }
    }

    private var swipeToDismissGesture: some Gesture {
        DragGesture()
            .onEnded { value in
                if value.translation.height > 30 {
                    dismiss()
                }
            }
    }

    // MARK: - Actions

    private func show(_ toast: Toast) {
        cancelDismissWorkItem()

        withAnimation(spring.logicallyComplete(after: 0.15), completionCriteria: .logicallyComplete) {
            if activeToast != nil {
                activeToast = nil
            }
        } completion: {
            withAnimation(spring) {
                activeToast = toast
            }
            scheduleDismiss(after: max(toast.duration, 1))
        }
    }

    private func dismiss() {
        withAnimation(spring) {
            activeToast = nil
        }
        cancelDismissWorkItem()
    }

    private func scheduleDismiss(after delay: CGFloat) {
        let item = DispatchWorkItem(block: dismiss)
        dismissWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }

    private func cancelDismissWorkItem() {
        dismissWorkItem?.cancel()
        dismissWorkItem = nil
    }
}

#Preview {
    ContentView()
}
