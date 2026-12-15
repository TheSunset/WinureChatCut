import type { ObservationRequest, AudioMediaRequest, PixelMediaRequest, BeatTrackingRequest, DepthGuideRequest, CameraMotionRequest, FaceIdentityRequest, FaceTrackingRequest, ObjectTrackingRequest, PlanarTrackingRequest, PortraitMatteRequest, DepthMatteRequest, ObjectMatteRequest } from "./index.js";
import type { CameraTrackingRangeRequest } from "./camera-tracking.js";
export type ProcessingRequest = (CameraTrackingRangeRequest & {
    processorType: "camera-tracking";
    selection: CameraTrackingRangeRequest["selection"] & {
        contentSha256: string;
    };
}) | ObservationRequest | AudioMediaRequest | PixelMediaRequest | BeatTrackingRequest | DepthGuideRequest | CameraMotionRequest | FaceIdentityRequest | FaceTrackingRequest | PlanarTrackingRequest | ObjectTrackingRequest | PortraitMatteRequest | DepthMatteRequest | ObjectMatteRequest;
