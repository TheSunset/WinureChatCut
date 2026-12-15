import type {
  MemoryItemModel,
  MemoryProjectModel,
  MemoryTimelineAssetModel,
  MemoryTrackModel,
  MemoryTranscription,
  TimelineClipLinkRecord,
} from "@chatcut/writing/model/contracts";
export const PROJECT_DATA_SCHEMA = "project-edit/v1" as const;

/** Public authoring types selected from the native model, without host implementation. */
type NativeFields<Model, Field extends PropertyKey> = Model extends object
  ? Pick<Model, Extract<keyof Model, Field>>
  : never;
type Asset = NativeFields<
  MemoryProjectModel["assets"][string],
  "id" | "name" | "projectId" | "type" | "duration" | "contentSha256"
>;
type ItemField =
  | "id"
  | "type"
  | "startFrame"
  | "durationFrames"
  | "assetId"
  | "direction"
  | "speed"
  | "sourceIn"
  | "enabled";
type AudioItem = Extract<MemoryItemModel, { type: "audio" }>;
type Item =
  | NativeFields<Exclude<MemoryItemModel, AudioItem>, ItemField>
  | NativeFields<
      AudioItem,
      | ItemField
      | "volume"
      | "audioPitchMode"
      | "fadeInDurationFrames"
      | "fadeOutDurationFrames"
    >;
type Transcription = Pick<MemoryTranscription, "assetId" | "status"> & {
  utterances: Array<
    Pick<
      MemoryTranscription["utterances"][number],
      "id" | "text" | "start" | "end" | "speakerId"
    > & {
      tokens: Array<
        Pick<
          MemoryTranscription["utterances"][number]["tokens"][number],
          "id" | "text" | "start" | "end"
        >
      >;
    }
  >;
};
export type PluginProjectModel = Pick<
  MemoryProjectModel,
  "projectId" | "frameRate"
> & {
  state: Pick<MemoryProjectModel["state"], "timelineId">;
  assets: Record<string, Asset>;
  transcriptionAssets: Transcription[];
  timelines: Record<
    string,
    Pick<MemoryTimelineAssetModel, "id" | "name"> & {
      items: Record<string, Item>;
      audioTracks: MemoryTrackModel[];
      videoTracks: MemoryTrackModel[];
      relations?: TimelineClipLinkRecord[];
    }
  >;
};
export type ReadonlyModel<T> = T extends
  | number
  | string
  | boolean
  | undefined
  | null
  ? T
  : T extends readonly (infer V)[]
    ? readonly ReadonlyModel<V>[]
    : { readonly [K in keyof T]: ReadonlyModel<T[K]> };
export type ProjectPluginData = Readonly<{
  schema: typeof PROJECT_DATA_SCHEMA;
  getSnapshot(): ReadonlyModel<PluginProjectModel>;
  subscribe(listener: () => void): () => void;
  /** Same native draft and validation as ProjectStore.updateProject; no parallel model. */
  updateProject(update: (project: PluginProjectModel) => void): Promise<void>;
}>;
