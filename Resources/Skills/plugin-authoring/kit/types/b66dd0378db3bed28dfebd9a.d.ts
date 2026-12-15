export interface ItemStabilization {
    cropPolicy: "auto" | "transparent";
    enabled: boolean;
    smoothingDurationSeconds: number;
    strength: number;
}
export declare const STABILIZATION_LEVEL_STRENGTH: {
    readonly "minimum-crop": 0.5;
    readonly recommended: 0.75;
    readonly "most-stable": 1;
};
export type StabilizationLevel = keyof typeof STABILIZATION_LEVEL_STRENGTH;
export declare function stabilizationLevelForStrength(strength: number): StabilizationLevel;
export declare const DEFAULT_ITEM_STABILIZATION: Readonly<ItemStabilization>;
