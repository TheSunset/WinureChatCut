export { defaultAppearanceSettings, appearanceFeatureValue, currentMakeup, } from "./values.js";
import { z } from "zod/v4";
import type { AppearanceKind } from "../contracts/processing.js";
export type { AppearanceKind } from "../contracts/processing.js";
export type AppearanceFeature = {
    control: "number" | "skin-tone" | "manual" | "preset";
    defaultValue: number;
    group: string;
    key: string;
    kind: AppearanceKind;
    max: number;
    min: number;
    name: string;
    onlyGlobal: boolean;
    presetOnly: boolean;
};
export type MakeupPreset = {
    category: string;
    defaultValue: number;
    exclusions: readonly string[];
    id: string;
    name: string;
};
export declare const appearanceStrokeSchema: z.ZodObject<{
    id: z.ZodString;
    personId: z.ZodString;
    space: z.ZodDefault<z.ZodEnum<{
        source: "source";
        "face-uv": "face-uv";
    }>>;
    tool: z.ZodEnum<{
        smooth: "smooth";
        liquify: "liquify";
        blemish: "blemish";
    }>;
    points: z.ZodArray<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
    size: z.ZodNumber;
    strength: z.ZodNumber;
    erase: z.ZodBoolean;
}, z.core.$strict>;
export declare const appearanceBodyRegionSchema: z.ZodObject<{
    id: z.ZodString;
    tool: z.ZodEnum<{
        scale: "scale";
        stretch: "stretch";
        slim: "slim";
    }>;
    center: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
    size: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
    rotation: z.ZodNumber;
    amount: z.ZodNumber;
}, z.core.$strict>;
export declare const appearanceSettingsSchema: z.ZodObject<{
    mode: z.ZodEnum<{
        individual: "individual";
        unified: "unified";
    }>;
    groups: z.ZodRecord<z.ZodString, z.ZodBoolean>;
    global: z.ZodRecord<z.ZodString, z.ZodNumber>;
    people: z.ZodRecord<z.ZodString, z.ZodRecord<z.ZodString, z.ZodNumber>>;
    skinTone: z.ZodObject<{
        id: z.ZodNullable<z.ZodString>;
        temperature: z.ZodNumber;
        amount: z.ZodNumber;
    }, z.core.$strict>;
    makeup: z.ZodRecord<z.ZodString, z.ZodObject<{
        selected: z.ZodRecord<z.ZodString, z.ZodObject<{
            id: z.ZodString;
            amount: z.ZodNumber;
        }, z.core.$strict>>;
        disabledParts: z.ZodArray<z.ZodString>;
    }, z.core.$strict>>;
    preset: z.ZodNullable<z.ZodObject<{
        id: z.ZodString;
        amount: z.ZodNumber;
    }, z.core.$strict>>;
    manual: z.ZodObject<{
        tool: z.ZodEnum<{
            smooth: "smooth";
            liquify: "liquify";
            blemish: "blemish";
        }>;
        size: z.ZodNumber;
        strength: z.ZodNumber;
        erase: z.ZodBoolean;
        protectFeatures: z.ZodBoolean;
        strokes: z.ZodArray<z.ZodObject<{
            id: z.ZodString;
            personId: z.ZodString;
            space: z.ZodDefault<z.ZodEnum<{
                source: "source";
                "face-uv": "face-uv";
            }>>;
            tool: z.ZodEnum<{
                smooth: "smooth";
                liquify: "liquify";
                blemish: "blemish";
            }>;
            points: z.ZodArray<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
            size: z.ZodNumber;
            strength: z.ZodNumber;
            erase: z.ZodBoolean;
        }, z.core.$strict>>;
    }, z.core.$strict>;
    bodyRegions: z.ZodArray<z.ZodObject<{
        id: z.ZodString;
        tool: z.ZodEnum<{
            scale: "scale";
            stretch: "stretch";
            slim: "slim";
        }>;
        center: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
        size: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
        rotation: z.ZodNumber;
        amount: z.ZodNumber;
    }, z.core.$strict>>;
}, z.core.$strict>;
export type AppearanceSettings = z.infer<typeof appearanceSettingsSchema>;
export type AppearanceStroke = z.infer<typeof appearanceStrokeSchema>;
export type AppearanceBodyRegion = z.infer<typeof appearanceBodyRegionSchema>;
export interface BeautyPreset {
    defaultValue: number;
    id: string;
    name: string;
    values: readonly {
        key: string;
        max: number;
        min: number;
        slider: string | null;
    }[];
}
export interface AppearanceDefinitions {
    beautyPresets: readonly BeautyPreset[];
    features: readonly AppearanceFeature[];
    makeupPresets: readonly MakeupPreset[];
}
export declare function readAppearanceSettings(value: unknown): AppearanceSettings;
export declare function appearanceFeature(definitions: AppearanceDefinitions, key: string): AppearanceFeature | undefined;
export declare function makeupPreset(definitions: AppearanceDefinitions, id: string): MakeupPreset | undefined;
export declare function changeAppearanceValue(definitions: AppearanceDefinitions, previous: AppearanceSettings, key: string, value: number, faceId?: string): AppearanceSettings;
export declare function resetAppearanceGroup(definitions: AppearanceDefinitions, previous: AppearanceSettings, group: string, faceId?: string): AppearanceSettings;
export declare function selectMakeup(definitions: AppearanceDefinitions, previous: AppearanceSettings, category: string, id: string | null, faceId?: string, amount?: number): AppearanceSettings;
export declare function applyBeautyPreset(definitions: AppearanceDefinitions, previous: AppearanceSettings, id: string | null, amount?: number, faceId?: string): AppearanceSettings;
