export type LutInfo = {
    id: string;
    name: string;
    path: string;
};
export type SystemFontFile = {
    families: string[];
    path: string;
};
export type FontFileError = {
    code: string;
    message: string;
    path: string;
};
export type FontRefreshResult = {
    directory: string;
    errors: FontFileError[];
};
export type AddedSystemFont = {
    alreadyInstalled: boolean;
    errors: FontFileError[];
    families: string[];
    files: SystemFontFile[];
};
export type LutFileError = {
    code: string;
    line: number;
    message: string;
    path: string;
};
export type LutList = {
    directory: string;
    errors: LutFileError[];
    files: LutInfo[];
};
export type AddedLut = LutInfo & {
    alreadyInstalled: boolean;
    errors: LutFileError[];
};
export type LutRefreshResult = {
    directory: string;
    errors: LutFileError[];
};
