import SwiftUI

struct PSNRemoteDeviceView: View {
	let onPlay: (PSNRemotePlay) -> Void
	@Environment(\.dismiss) private var dismiss
	@State private var showingSignIn = false
	@State private var signIn: PSNAuth.SignIn?
	@State private var devices: [PSNRemoteDevice] = []
	@State private var loading = false
	@State private var error: String?

	var body: some View {
		NavigationStack {
			List {
				if loading {
					ProgressView("Looking for PS5 consoles…")
				} else if let signIn, !devices.isEmpty {
					ForEach(devices) { device in
						Button(device.name) { onPlay(PSNRemotePlay(signIn: signIn, device: device)) }
					}
				} else {
					if let error { Text(error).foregroundStyle(.secondary) }
					Button("Sign in to PSN") { showingSignIn = true }
				}
			}
			.navigationTitle("Play via PSN")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
			}
			.sheet(isPresented: $showingSignIn) {
				PSNSignInView(onRemoteSignIn: { signIn = $0 }, onAccountID: { _ in })
			}
			.task(id: signIn?.accessToken) {
				guard let signIn else { return }
				loading = true
				defer { loading = false }
				do {
					devices = try await PSNRemotePlay.devices(for: signIn)
					error = devices.isEmpty ? "No PS5 with Remote Play enabled was found on this account." : nil
				} catch {
					self.error = error.localizedDescription
				}
			}
		}
	}
}
