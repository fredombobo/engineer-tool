import { HistoryRecord } from '../domain/core/Models';
import { AppThemeId } from '../ui/theme/Tokens';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

export interface AppStateSnapshot {
  disclaimerAccepted: boolean;
  theme: AppThemeId;
  recentTools: string[];
  favoriteTools: string[];
  historyRecords: HistoryRecord[];
}

export type AppStateListener = (snapshot: AppStateSnapshot) => void;

const MAX_RECENT_TOOLS = 4;
const MAX_HISTORY_RECORDS = 50;

export class AppStateStore {
  private preferencesStore?: preferences.Preferences;
  private listeners: AppStateListener[] = [];

  private state: AppStateSnapshot = {
    disclaimerAccepted: false,
    theme: 'teal',
    recentTools: [],
    favoriteTools: [],
    historyRecords: []
  };

  async initialize(context: common.Context): Promise<void> {
    try {
      this.preferencesStore = await preferences.getPreferences(context, 'engineering_tools_state');
      const raw = await this.preferencesStore.get('snapshot', '');
      if (typeof raw === 'string' && raw.length > 0) {
        const parsed = JSON.parse(raw) as AppStateSnapshot;
        this.state = {
          disclaimerAccepted: !!parsed.disclaimerAccepted,
          theme: this.normalizeTheme(parsed.theme),
          recentTools: Array.isArray(parsed.recentTools) ? parsed.recentTools.slice(0, MAX_RECENT_TOOLS) : [],
          favoriteTools: Array.isArray(parsed.favoriteTools) ? parsed.favoriteTools : [],
          historyRecords: Array.isArray(parsed.historyRecords) ? parsed.historyRecords.slice(0, MAX_HISTORY_RECORDS) : []
        };
      }
    } catch (err) {
      console.warn(`Preferences initialization failed: ${JSON.stringify(err)}`);
    } finally {
      this.notify();
    }
  }

  subscribe(listener: AppStateListener): void {
    this.listeners.push(listener);
    listener(this.getSnapshot());
  }

  getSnapshot(): AppStateSnapshot {
    return {
      disclaimerAccepted: this.state.disclaimerAccepted,
      theme: this.state.theme,
      recentTools: this.state.recentTools.slice(),
      favoriteTools: this.state.favoriteTools.slice(),
      historyRecords: this.state.historyRecords.slice()
    };
  }

  acceptDisclaimer(): AppStateSnapshot {
    this.state.disclaimerAccepted = true;
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  setTheme(theme: AppThemeId): AppStateSnapshot {
    this.state.theme = this.normalizeTheme(theme);
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  addRecentTool(toolId: string): AppStateSnapshot {
    const next = this.state.recentTools.filter((id: string) => id !== toolId);
    next.unshift(toolId);
    this.state.recentTools = next.slice(0, MAX_RECENT_TOOLS);
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  toggleFavorite(toolId: string): AppStateSnapshot {
    if (this.state.favoriteTools.includes(toolId)) {
      this.state.favoriteTools = this.state.favoriteTools.filter((id: string) => id !== toolId);
    } else {
      this.state.favoriteTools = this.state.favoriteTools.concat([toolId]);
    }
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  removeFavorite(toolId: string): AppStateSnapshot {
    this.state.favoriteTools = this.state.favoriteTools.filter((id: string) => id !== toolId);
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  clearFavorites(): AppStateSnapshot {
    this.state.favoriteTools = [];
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  isFavorite(toolId: string): boolean {
    return this.state.favoriteTools.includes(toolId);
  }

  addHistory(record: HistoryRecord): AppStateSnapshot {
    this.state.historyRecords = [record].concat(this.state.historyRecords).slice(0, MAX_HISTORY_RECORDS);
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  clearHistory(): AppStateSnapshot {
    this.state.historyRecords = [];
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  removeHistoryRecord(recordId: string): AppStateSnapshot {
    this.state.historyRecords = this.state.historyRecords.filter((record: HistoryRecord) => record.id !== recordId);
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  clearRecentTools(): AppStateSnapshot {
    this.state.recentTools = [];
    this.persist();
    this.notify();
    return this.getSnapshot();
  }

  private normalizeTheme(value: string | undefined): AppThemeId {
    if (value === 'berryGray' || value === 'night') {
      return value;
    }
    return 'teal';
  }

  private notify(): void {
    const snapshot = this.getSnapshot();
    this.listeners.forEach((listener: AppStateListener) => {
      listener(snapshot);
    });
  }

  private persist(): void {
    if (!this.preferencesStore) {
      return;
    }
    this.preferencesStore.put('snapshot', JSON.stringify(this.state))
      .then(() => this.preferencesStore?.flush())
      .catch((err: Error) => {
        console.warn(`Preferences persist failed: ${err.message}`);
      });
  }
}

// Local-first state boundary. The app starts from memory and persists through HarmonyOS Preferences when available.
export const appStateStore = new AppStateStore();
