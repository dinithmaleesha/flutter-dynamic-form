import { FormsService } from './forms.service';
export declare class FormsController {
    private readonly formsService;
    constructor(formsService: FormsService);
    getFormIds(): string[];
    getFormById(id: string): Record<string, unknown>;
}
