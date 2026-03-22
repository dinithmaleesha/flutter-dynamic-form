import { Controller, Get, Param } from '@nestjs/common';
import { FormsService } from './forms.service';

@Controller('forms')
export class FormsController {
  constructor(private readonly formsService: FormsService) {}

  @Get()
  getFormIds(): string[] {
    return this.formsService.getFormIds();
  }

  @Get(':id')
  getFormById(@Param('id') id: string): Record<string, unknown> {
    return this.formsService.getFormById(id);
  }
}
