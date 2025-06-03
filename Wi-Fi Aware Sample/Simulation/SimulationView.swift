/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
The simulation view containing the simulation scene, the buttons to start and stop networking, and the paired devices list.
*/

import SwiftUI
import SpriteKit
import OSLog

struct SimulationView: View {
    private let mode: SimulationEngine.Mode

    var scene = SimulationScene()
    @State private var engine: SimulationEngine?
    @State private var networkTask: Task<Void, Error>?

    init(mode: SimulationEngine.Mode) {
        self.mode = mode
    }

    var body: some View {
        GeometryReader { geoReader in
            VStack {
                if let engine {
                    HStack {
                        DeviceDiscoveryPairingView(mode: mode)

                        Spacer()

                        Button {
                            if engine.networkState == .running {
                                logger.info("Cancel Network Task")
                                networkTask?.cancel()
                                networkTask = nil
                            } else {
                                logger.info("Start Network Task")
                                networkTask = engine.run()
                            }
                        } label: {
                            let buttonImage = Image(systemName: "dot.radiowaves.left.and.right")
                            if engine.networkState == .running {
                                buttonImage.symbolEffect(.variableColor.cumulative.dimInactiveLayers.reversing, options: .repeat(.continuous))
                            } else {
                                buttonImage.symbolEffectsRemoved()
                            }

                            Text(engine.networkState.description(for: mode, isConnected: !engine.deviceConnections.isEmpty))
                        }
                        .buttonStyle(.borderedProminent).controlSize(.extraLarge)
                        .tint(engine.networkState == .running ? .green : .blue)
                        .padding()
                        .disabled(mode == .viewer && !engine.deviceConnections.isEmpty)
                    }

                    SpriteView(scene: scene, debugOptions: [.showsFPS])

                    PairedDevicesView(engine: engine)
                        .frame(height: 0.1 * geoReader.size.height)
                }
            }
            .task {
                let minDimension = min(geoReader.size.width, geoReader.size.height)
                scene.size = .init(width: minDimension, height: minDimension)
                scene.scaleMode = .aspectFill

                engine = await .init(mode: mode)
                engine?.setup(with: scene)
            }
        }
    }
}
