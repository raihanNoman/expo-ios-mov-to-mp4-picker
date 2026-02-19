import ExpoModulesCore
import UIKit
import AVFoundation

public class ExpoIosMovToMp4PickerModule: Module {
    private var resolver: (([String: Any]) -> Void)?
    private var rejecter: ((String, String, Error?) -> Void)?
    private var picker: UIImagePickerController?
    private var delegate: VideoPickerDelegate?

  public func definition() -> ModuleDefinition {
    Name("ExpoIosMovToMp4Picker")

      // Exported asynchronous function to pick and trim video
        AsyncFunction("pickVideoAsync") { (promise: Promise) in
            self.resolver = { trimmedVideoUrl in
                promise.resolve(trimmedVideoUrl)
            }
            self.rejecter = { code, message, error in
                promise.reject(code, message)
            }
            DispatchQueue.main.async {
                self.presentImagePicker()
            }
        }
    }

    // MARK: - Image Picker Presentation
    private func presentImagePicker() {
        guard let topVC = UIApplication.shared.getTopViewController() else {
            self.rejectWithError(code: "NO_VIEW_CONTROLLER", message: "Could not find top view controller", error: nil)
            return
        }

        self.picker = UIImagePickerController()
        self.picker?.sourceType = .photoLibrary
        self.picker?.mediaTypes = ["public.movie"]
        self.delegate = VideoPickerDelegate(module: self)
        self.picker?.delegate = self.delegate
        self.picker?.allowsEditing = true

        topVC.present(self.picker!, animated: true, completion: nil)
    }

    // MARK: - Video Trimming
   func trimAndCompressVideo(sourceURL: URL, destinationURL: URL, startTime: Float64, endTime: Float64, completion: @escaping (Bool, Error?) -> Void) {
        let asset = AVAsset(url: sourceURL)
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: choosePreset(for: asset)) else {
            completion(false, NSError(domain: "ExportSession", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not create export session"]))
            return
        }

        exportSession.outputURL = destinationURL
        exportSession.outputFileType = .mp4
        let start = CMTime(seconds: startTime, preferredTimescale: 600)
        let end = CMTime(seconds: endTime, preferredTimescale: 600)
        let timeRange = CMTimeRange(start: start, end: end)
        exportSession.timeRange = timeRange

        exportSession.exportAsynchronously {
            switch exportSession.status {
            case .completed:
                completion(true, nil)
            case .failed, .cancelled:
                completion(false, exportSession.error)
            default:
                break
            }
        }
    }

      // MARK: - Audio Extraction
    func extractAudio(sourceURL: URL, destinationURL: URL, completion: @escaping (Bool, Error?) -> Void) {
        let asset = AVAsset(url: sourceURL)
//        presetName: AVAssetExportPresetAppleM4A
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetLowQuality) else {
            completion(false, NSError(domain: "ExportSession", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not create export session for audio"]))
            return
        }

        exportSession.outputURL = destinationURL
        exportSession.outputFileType = .mp4/*.m4a*/
//        exportSession.audioTimePitchAlgorithm = .timeDomain // Ensures compatibility
        exportSession.timeRange = CMTimeRange(start: .zero, duration: asset.duration)

        exportSession.exportAsynchronously {
            switch exportSession.status {
            case .completed:
                completion(true, nil)
            case .failed, .cancelled:
                completion(false, exportSession.error)
            default:
                break
            }
        }
    }

        // MARK: - Preset Selection
    private func choosePreset(for asset: AVAsset) -> String {
        let tracks = asset.tracks(withMediaType: .video)
        guard let videoTrack = tracks.first else { return AVAssetExportPreset1280x720 }

        let size = videoTrack.naturalSize.applying(videoTrack.preferredTransform)
        let width = abs(size.width)
        let height = abs(size.height)
     
        if width > 1280 || height > 720 {
            return AVAssetExportPreset1280x720
        } else {
            return AVAssetExportPresetPassthrough // No compression if below 720p
        }
    }

    // MARK: - Resolve and Reject Helpers
 func resolveWithTrimmedVideo(videoURL: URL, audioURL: URL) {
        var videoInfo: [String: Any] = [:]
        let videoAsset = AVAsset(url: videoURL)
        let audioAsset = AVAsset(url: audioURL)

        // Video Info
        videoInfo["videoUri"] = videoURL.absoluteString
        videoInfo["videoMimeType"] = "video/mp4"
        videoInfo["duration"] = CMTimeGetSeconds(videoAsset.duration)

        if let track = videoAsset.tracks(withMediaType: .video).first {
            let size = track.naturalSize.applying(track.preferredTransform)
            videoInfo["width"] = abs(size.width)
            videoInfo["height"] = abs(size.height)
        }

        if let fileSize = try? FileManager.default.attributesOfItem(atPath: videoURL.path)[.size] as? NSNumber {
            videoInfo["videoFileSize"] = fileSize.int64Value
        }

        // Audio Info
        videoInfo["audioUri"] = audioURL.absoluteString
        videoInfo["audioMimeType"] = "video/mp4"// "audio/m4a"

        if let audioFileSize = try? FileManager.default.attributesOfItem(atPath: audioURL.path)[.size] as? NSNumber {
            videoInfo["audioFileSize"] = audioFileSize.int64Value
        }

        print("Resolved video info: \(videoInfo)")
        self.resolver?(videoInfo)
        self.cleanup()
    }

    func rejectWithError(code: String, message: String, error: Error?) {
        self.rejecter?(code, message, error)
        self.cleanup()
    }

    // MARK: - Cleanup
    private func cleanup() {
        self.resolver = nil
        self.rejecter = nil
        self.delegate = nil
        self.picker = nil
    }
}
