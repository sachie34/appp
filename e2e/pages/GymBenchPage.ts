import { type Page, type Locator, expect } from '@playwright/test';

export class GymBenchPage {
  readonly page: Page;
  readonly drillsTab: Locator;
  readonly savedSettingsTab: Locator;
  readonly searchInput: Locator;
  readonly allTrackChip: Locator;
  readonly offlineBanner: Locator;
  readonly retryButton: Locator;
  readonly saveRoutineButton: Locator;
  readonly removeRoutineButton: Locator;
  readonly compactCardsSwitch: Locator;
  readonly clearCacheTile: Locator;
  readonly confirmClearCacheButton: Locator;

  constructor(page: Page) {
    this.page = page;
    this.drillsTab = page.getByRole('button', { name: 'Drills' });
    this.savedSettingsTab = page.getByRole('button', { name: 'Saved & Settings' });
    this.searchInput = page.getByRole('textbox');
    this.allTrackChip = page.getByRole('button', { name: 'All' });
    this.offlineBanner = page.getByText(/Offline — showing cached drills/i);
    this.retryButton = page.getByRole('button', { name: 'Retry' });
    this.saveRoutineButton = page.getByRole('button', { name: 'Save to Routine' });
    this.removeRoutineButton = page.getByRole('button', { name: 'Remove from Routine' });
    this.compactCardsSwitch = page.getByRole('switch', { name: /Compact cards/i });
    this.clearCacheTile = page.getByText('Clear Cached API Data');
    this.confirmClearCacheButton = page.getByRole('button', { name: 'Clear Cache' });
  }

  async goto() {
    await this.page.goto('/');
    // Flutter web renders semantics tree after initial canvas/HTML mount
    await this.page.locator('flt-semantics-placeholder').dispatchEvent('click').catch(() => {});
  }

  trackChip(trackNumber: number): Locator {
    return this.page.getByRole('button', { name: `Track ${trackNumber}`, exact: true });
  }

  drillCardByNumber(drillNumber: number): Locator {
    return this.page.getByText(`Drill #${drillNumber}`).first();
  }

  async searchDrills(query: string) {
    await this.searchInput.fill(query);
  }

  async clearSearch() {
    const clearButton = this.page.getByRole('button', { name: 'Clear search' });
    if (await clearButton.isVisible()) {
      await clearButton.click();
    }
  }

  async openDrillDetail(drillNumber: number) {
    await this.drillCardByNumber(drillNumber).click();
    await expect(this.page.getByText('Training Notes')).toBeVisible();
  }

  async goToSavedAndSettings() {
    await this.savedSettingsTab.click();
    await expect(this.page.getByText('Saved Routine')).toBeVisible();
  }

  async goToDrills() {
    await this.drillsTab.click();
    await expect(this.page.getByText('GymBench Drills')).toBeVisible();
  }
}
