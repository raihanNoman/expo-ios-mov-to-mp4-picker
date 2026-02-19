import UIKit
import AVFoundation
import AVKit

protocol VideoTrimmerDelegate: AnyObject {
    func videoTrimmerDidCancel()
    func videoTrimmer(didFinishTrimming videoURL: URL)
}

class VideoTrimmerViewController: UIViewController {
    let videoURL: URL
    weak var delegate: VideoTrimmerDelegate?

    private var player: AVPlayer!
    private var playerLayer: AVPlayerLayer!
    private var isPlaying = false

    private var startTime: CMTime = .zero
    private var endTime: CMTime = .zero
    private var duration: CMTime = .zero

    private let slider = UISlider()
    private let playButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)
    private let chooseButton = UIButton(type: .system)

    init(videoURL: URL) {
        self.videoURL = videoURL
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .black

        setupPlayer()
        setupUI()
    }

    private func setupPlayer() {
        let asset = AVAsset(url: videoURL)
        duration = asset.duration
        endTime = duration

        let item = AVPlayerItem(asset: asset)
        player = AVPlayer(playerItem: item)

        playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspect
        playerLayer.frame = CGRect(x: 0, y: 50, width: view.bounds.width, height: view.bounds.height - 200)
        view.layer.addSublayer(playerLayer)

        // Observe when the player reaches the end
        NotificationCenter.default.addObserver(self, selector: #selector(playerDidFinishPlaying), name: .AVPlayerItemDidPlayToEndTime, object: item)
    }

    private func setupUI() {
        // Slider
        slider.frame = CGRect(x: 20, y: 20, width: view.bounds.width - 40, height: 30)
        slider.minimumValue = 0
        slider.maximumValue = Float(CMTimeGetSeconds(duration))
        slider.value = slider.maximumValue
        slider.addTarget(self, action: #selector(sliderValueChanged(_:)), for: .valueChanged)
        view.addSubview(slider)

        // Cancel Button
        cancelButton.frame = CGRect(x: 20, y: view.bounds.height - 60, width: 80, height: 40)
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        view.addSubview(cancelButton)

        // Play Button
        playButton.frame = CGRect(x: (view.bounds.width - 80)/2, y: view.bounds.height - 60, width: 80, height: 40)
        playButton.setTitle("Play", for: .normal)
        playButton.addTarget(self, action: #selector(playTapped), for: .touchUpInside)
        view.addSubview(playButton)

        // Choose Button
        chooseButton.frame = CGRect(x: view.bounds.width - 100, y: view.bounds.height - 60, width: 80, height: 40)
        chooseButton.setTitle("Choose", for: .normal)
        chooseButton.addTarget(self, action: #selector(chooseTapped), for: .touchUpInside)
        view.addSubview(chooseButton)
    }

    @objc private func sliderValueChanged(_ sender: UISlider) {
        endTime = CMTime(seconds: Double(sender.value), preferredTimescale: duration.timescale)
        player.seek(to: startTime)
        if isPlaying {
            player.play()
        }
    }

    @objc private func playTapped() {
        if isPlaying {
            player.pause()
            playButton.setTitle("Play", for: .normal)
        } else {
            player.seek(to: startTime)
            player.play()
            playButton.setTitle("Pause", for: .normal)
        }
        isPlaying.toggle()
    }

    @objc private func cancelTapped() {
        player.pause()
        delegate?.videoTrimmerDidCancel()
        dismiss(animated: true, completion: nil)
    }

    @objc private func chooseTapped() {
        player.pause()
        exportTrimmedVideo()
    }

    @objc private func playerDidFinishPlaying() {
        player.seek(to: startTime)
        if isPlaying {
            player.play()
        }
    }

    private func exportTrimmedVideo() {
        let asset = AVAsset(url: videoURL)
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetHighestQuality) else {
            delegate?.videoTrimmer(didFinishTrimming: videoURL) // Return original if export fails
            dismiss(animated: true, completion: nil)
            return
        }

        let tempDir = FileManager.default.temporaryDirectory
        let outputFilename = UUID().uuidString + ".mp4"
        let outputURL = tempDir.appendingPathComponent(outputFilename)

        exportSession.outputURL = outputURL
        exportSession.outputFileType = .mp4

        let timeRange = CMTimeRange(start: startTime, end: endTime)
        exportSession.timeRange = timeRange

        exportSession.exportAsynchronously {
            DispatchQueue.main.async {
                switch exportSession.status {
                case .completed:
                    self.delegate?.videoTrimmer(didFinishTrimming: outputURL)
                case .failed, .cancelled:
                    self.delegate?.videoTrimmer(didFinishTrimming: self.videoURL) // Return original if export fails
                default:
                    break
                }
                self.dismiss(animated: true, completion: nil)
            }
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
