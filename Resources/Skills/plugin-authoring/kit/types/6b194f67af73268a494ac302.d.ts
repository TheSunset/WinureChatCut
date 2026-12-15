import type { Microseconds, ObjectMatteBox, ObjectMattePoint, ObjectMatteRefinement, ObjectMatteSelection } from "./index.js";
import type { MatteSampleResult } from "./processing-results.js";
export type ObjectMattePreviewRequest = {
    capabilityId?: string;
    consumerItemId: string;
    contentSha256: string;
    mediaKind: "image" | "video" | "gif";
    /** Selects the object inside the box; promptPoints then refine it. */
    promptBox?: ObjectMatteBox;
    promptPoints?: readonly ObjectMattePoint[];
    promptX: number;
    promptY: number;
    /**
     * Refines the confirmed selection at a later source time instead of
     * selecting at `timestamp`, which stays the source's selectable frame.
     */
    refine?: {
        selection: ObjectMatteSelection;
        timestamp: Microseconds;
    };
    requestId?: string;
    /**
     * Selects a video on this source time instead of at `timestamp`, which
     * stays the source's selectable frame; tracking runs both ways from it.
     */
    selectAt?: Microseconds;
    sourcePath: string;
    timestamp: Microseconds;
    toolId?: string;
};
export type ObjectMattePreviewResult = MatteSampleResult & {
    objectCount?: number;
    selectionId: string;
};
export type ObjectMattePreviewReference = {
    capabilityId?: string;
    consumerItemId: string;
    contentSha256: string;
    promptBox?: ObjectMatteBox;
    promptPoints?: readonly ObjectMattePoint[];
    promptX: number;
    promptY: number;
    refinements?: readonly ObjectMatteRefinement[];
    selectionId: string;
    timestamp: Microseconds;
    toolId?: string;
};
