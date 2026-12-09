import { test, expect } from '@playwright/test';
import { GymBenchPage } from '../pages/GymBenchPage';

const MOCK_POSTS = [
  {
    userId: 1,
    id: 1,
    title: 'Barbell Bench Press',
    body: '4 sets of 8 reps with controlled eccentric and 2-second pause.',
  },
  {
    userId: 2,
    id: 11,
    title: 'Romanian Deadlift',
    body: '3 sets of 10 reps focusing on posterior chain tension.',
  },
  {
    userId: 3,
    id: 25,
    title: 'Weighted Pull-Up',
    body: '5 sets of 5 reps from dead hang to chin over bar.',
  },
];

test.describe('GymBench End-to-End Flows', () => {
  test('loads drills online, searches by title/ID, and filters by Routine Track', async ({ page }) => {
    await page.route('https://jsonplaceholder.typicode.com/posts', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(MOCK_POSTS),
      });
    });

    const app = new GymBenchPage(page);
    await app.goto();

    await expect(app.drillCardByNumber(1)).toBeVisible();
    await expect(page.getByText('Barbell Bench Press')).toBeVisible();
    await expect(page.getByText('Romanian Deadlift')).toBeVisible();

    // Filter by Routine Track 2
    await app.trackChip(2).click();
    await expect(page.getByText('Romanian Deadlift')).toBeVisible();
    await expect(page.getByText('Barbell Bench Press')).toBeHidden();

    // Reset track filter and search by drill ID
    await app.allTrackChip.click();
    await app.searchDrills('25');
    await expect(page.getByText('Weighted Pull-Up')).toBeVisible();
    await expect(page.getByText('Romanian Deadlift')).toBeHidden();
  });

  test('bookmarks drill in Detail view and persists in Saved & Settings across reload', async ({ page }) => {
    await page.route('https://jsonplaceholder.typicode.com/posts', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(MOCK_POSTS),
      });
    });

    const app = new GymBenchPage(page);
    await app.goto();

    await app.openDrillDetail(11);
    await expect(page.getByText('Routine Track 2')).toBeVisible();
    await app.saveRoutineButton.click();
    await expect(app.removeRoutineButton).toBeVisible();

    await page.goBack();
    await app.goToSavedAndSettings();
    await expect(page.getByText('Romanian Deadlift')).toBeVisible();

    // Toggle compact mode and reload page to verify Hive/IndexedDB persistence
    await app.compactCardsSwitch.click();
    await page.reload();
    await app.goto();

    await app.goToSavedAndSettings();
    await expect(page.getByText('Romanian Deadlift')).toBeVisible();
    await expect(app.compactCardsSwitch).toBeChecked();
  });

  test('falls back to Hive cached drills with OfflineBanner when network fails after initial sync', async ({ page }) => {
    let failRequests = false;

    await page.route('https://jsonplaceholder.typicode.com/posts', async (route) => {
      if (failRequests) {
        await route.abort('internetdisconnected');
        return;
      }
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(MOCK_POSTS),
      });
    });

    const app = new GymBenchPage(page);
    await app.goto();
    await expect(page.getByText('Barbell Bench Press')).toBeVisible();

    // Simulate airplane mode / offline reload
    failRequests = true;
    await page.reload();
    await app.goto();

    await expect(app.offlineBanner).toBeVisible();
    await expect(page.getByText('Barbell Bench Press')).toBeVisible();
  });

  test('shows error state and Retry button when offline with empty cache, then recovers online', async ({ page }) => {
    let failRequests = true;

    await page.route('https://jsonplaceholder.typicode.com/posts', async (route) => {
      if (failRequests) {
        await route.abort('internetdisconnected');
        return;
      }
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(MOCK_POSTS),
      });
    });

    const app = new GymBenchPage(page);
    await app.goto();

    await expect(page.getByText('Could Not Load Drills')).toBeVisible();
    await expect(app.retryButton).toBeVisible();

    // Restore network and click Retry
    failRequests = false;
    await app.retryButton.click();

    await expect(page.getByText('Barbell Bench Press')).toBeVisible();
    await expect(app.offlineBanner).toBeHidden();
  });
});
