import ChiakiKit
import Foundation

struct PSNRemoteDevice: Identifiable {
	let name: String
	let id: Data
}

struct PSNRemotePlay {
	let signIn: PSNAuth.SignIn
	let device: PSNRemoteDevice

	private static let queue = DispatchQueue(label: "iPlay5.PSNRemotePlay", qos: .userInitiated)

	enum Failure: LocalizedError {
		case devices(Int32)
		case connect(Int32)

		var errorDescription: String? {
			switch self {
			case .devices(let code): "Couldn't list PS5 consoles through PSN (error \(code))."
			case .connect(let code): "Couldn't reach the PS5 through PSN (error \(code))."
			}
		}
	}

	final class Connection {
		let handle: OpaquePointer

		init(handle: OpaquePointer) { self.handle = handle }

		deinit {
			let handle = handle
			PSNRemotePlay.queue.async { ck_psn_connection_destroy(handle) }
		}
	}

	static func devices(for signIn: PSNAuth.SignIn) async throws -> [PSNRemoteDevice] {
		try await withCheckedThrowingContinuation { continuation in
			queue.async {
				var devices: UnsafeMutablePointer<CKPSNDevice>?
				var count = 0
				let error = ck_psn_list_devices(signIn.accessToken, &devices, &count)
				defer { ck_psn_free_devices(devices) }
				guard error == 0 else {
					continuation.resume(throwing: Failure.devices(error))
					return
				}
				let result = UnsafeBufferPointer(start: devices, count: count).map { device in
					let name = withUnsafeBytes(of: device.name) { bytes in
						String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
					}
					let id = withUnsafeBytes(of: device.uid) { Data($0) }
					return PSNRemoteDevice(name: name.isEmpty ? "PS5" : name, id: id)
				}
				continuation.resume(returning: result)
			}
		}
	}

	func connect() async throws -> Connection {
		try await withCheckedThrowingContinuation { continuation in
			Self.queue.async {
				var handle: OpaquePointer?
				let error = device.id.withUnsafeBytes { bytes in
					ck_psn_connect(signIn.accessToken, bytes.bindMemory(to: UInt8.self).baseAddress, &handle)
				}
				if error == 0, let handle {
					continuation.resume(returning: Connection(handle: handle))
				} else {
					continuation.resume(throwing: Failure.connect(error))
				}
			}
		}
	}
}
