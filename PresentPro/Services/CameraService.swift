//
//  CameraService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import AVFoundation
import CoreGraphics

enum CameraServiceError: LocalizedError, Equatable {
    case cameraUnavailable
    case cannotAddInput
    case cannotAddOutput

    var errorDescription: String? {
        switch self {
        case .cameraUnavailable:
            return "Front camera is unavailable."
        case .cannotAddInput:
            return "Unable to configure camera input."
        case .cannotAddOutput:
            return "Unable to configure camera output."
        }
    }
}

protocol CameraFrameProviding: AnyObject {
    var session: AVCaptureSession { get }
    var onFrame: ((CMSampleBuffer) -> Void)? { get set }
    var zoomRange: ClosedRange<CGFloat> { get }
    func start() throws
    func stop()
    func setZoomFactor(_ factor: CGFloat)
}

final class CameraService: NSObject, CameraFrameProviding {
    let session = AVCaptureSession()
    var onFrame: ((CMSampleBuffer) -> Void)?
    private(set) var zoomRange: ClosedRange<CGFloat> = 1.0...1.0

    private let sessionQueue = DispatchQueue(label: "presentpro.camera.session")
    private let outputQueue = DispatchQueue(label: "presentpro.camera.output")
    private var isConfigured = false
    private let videoOutput = AVCaptureVideoDataOutput()
    private var cameraDevice: AVCaptureDevice?
    private var pendingZoomFactor: CGFloat?

    func start() throws {
        try configureIfNeeded()
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if !self.session.isRunning {
                self.session.startRunning()
            }
        }
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    private func configureIfNeeded() throws {
        guard !isConfigured else { return }

        session.beginConfiguration()
        session.sessionPreset = .high

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                   for: .video,
                                                   position: .front) else {
            session.commitConfiguration()
            throw CameraServiceError.cameraUnavailable
        }
        cameraDevice = camera

        let input = try AVCaptureDeviceInput(device: camera)
        guard session.canAddInput(input) else {
            session.commitConfiguration()
            throw CameraServiceError.cannotAddInput
        }
        session.addInput(input)

        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.setSampleBufferDelegate(self, queue: outputQueue)

        guard session.canAddOutput(videoOutput) else {
            session.commitConfiguration()
            throw CameraServiceError.cannotAddOutput
        }
        session.addOutput(videoOutput)

        if let connection = videoOutput.connection(with: .video) {
            if connection.isVideoRotationAngleSupported(90) {
                connection.videoRotationAngle = 90
            }
            connection.isVideoMirrored = false
        }

        let minZoom = camera.minAvailableVideoZoomFactor
        let maxZoom = max(minZoom, camera.maxAvailableVideoZoomFactor)
        zoomRange = minZoom...maxZoom

        if let pendingZoomFactor {
            applyZoomFactor(pendingZoomFactor)
            self.pendingZoomFactor = nil
        }

        session.commitConfiguration()
        isConfigured = true
    }

    func setZoomFactor(_ factor: CGFloat) {
        guard isConfigured else {
            pendingZoomFactor = factor
            return
        }
        applyZoomFactor(factor)
    }

    private func applyZoomFactor(_ factor: CGFloat) {
        guard let cameraDevice else { return }
        let clamped = min(max(factor, zoomRange.lowerBound), zoomRange.upperBound)
        sessionQueue.async {
            do {
                try cameraDevice.lockForConfiguration()
                cameraDevice.videoZoomFactor = clamped
                cameraDevice.unlockForConfiguration()
            } catch {
                return
            }
        }
    }
}

extension CameraService: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        onFrame?(sampleBuffer)
    }
}
