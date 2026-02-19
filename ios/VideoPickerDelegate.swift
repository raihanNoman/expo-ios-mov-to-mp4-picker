import UIKit
import AVFoundation

class VideoPickerDelegate: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    weak var module: ExpoIosMovToMp4PickerModule?

    init(module: ExpoIosMovToMp4PickerModule) {
        self.module = module
    }

    // User cancelled the picker
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
        module?.rejectWithError(code: "CANCELLED", message: "User cancelled image picker", error: nil)
    }

    // User picked a media
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true, completion: nil)

        guard let mediaURL = info[.mediaURL] as? URL else {
            module?.rejectWithError(code: "NO_MEDIA", message: "No media found", error: nil)
            return
        }

        // Define temporary output URLs

        let tempDir = FileManager.default.temporaryDirectory
        let videoOutputURL = tempDir.appendingPathComponent("\(UUID().uuidString).mp4")
        let audioOutputURL = tempDir.appendingPathComponent("\(UUID().uuidString).m4a")


        let asset = AVAsset(url: mediaURL)
        let duration = asset.duration
        let durationSeconds = CMTimeGetSeconds(duration)

        // // Define trimming range (e.g., first 30 seconds or full duration if shorter)
        // let maxTrimDuration: Float64 = 30 // Maximum duration in seconds
        // let trimEndTime = min(maxTrimDuration, durationSeconds)

        let outputURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("\(UUID().uuidString).mp4")

          // Trim and Compress Video
        module?.trimAndCompressVideo(sourceURL: mediaURL, destinationURL: videoOutputURL, startTime: 0, endTime: durationSeconds) { success, error in
            if success {
                // Extract Audio
                self.module?.extractAudio(sourceURL: videoOutputURL, destinationURL: audioOutputURL) { audioSuccess, audioError in
                    if audioSuccess {
                        // Resolve with video and audio info
                        self.module?.resolveWithTrimmedVideo(videoURL: videoOutputURL, audioURL: audioOutputURL)
                    } else {
                        self.module?.rejectWithError(code: "AUDIO_EXTRACT_FAILED", message: audioError?.localizedDescription ?? "Audio extraction failed", error: audioError)
                    }
                }
            } else {
                self.module?.rejectWithError(code: "TRIM_FAILED", message: error?.localizedDescription ?? "Video trimming failed", error: error)
            }
        }
    }
}
