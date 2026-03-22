import { Injectable, NotFoundException } from '@nestjs/common';
import * as fs from 'fs';
import * as path from 'path';

@Injectable()
export class FormsService {
  private readonly dataDir = path.join(__dirname, '..', '..', 'data', 'forms');

  getFormIds(): string[] {
    const files = fs.readdirSync(this.dataDir);
    return files
      .filter((f) => f.endsWith('.json'))
      .map((f) => path.basename(f, '.json'));
  }

  getFormById(id: string): Record<string, unknown> {
    const filePath = path.join(this.dataDir, `${id}.json`);

    if (!fs.existsSync(filePath)) {
      throw new NotFoundException(`Form "${id}" not found`);
    }

    const raw = fs.readFileSync(filePath, 'utf-8');
    return JSON.parse(raw) as Record<string, unknown>;
  }
}
