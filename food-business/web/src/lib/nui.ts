export const isBrowser = !(window as unknown as { invokeNative?: unknown }).invokeNative;

const resourceName: string =
  (window as unknown as { GetParentResourceName?: () => string }).GetParentResourceName?.() ?? 'food-business';

type MockHandler = (data: unknown) => unknown;
const mocks: Record<string, MockHandler> = {};

/** Tarayıcıda (dev) çalışırken NUI callback'lerini taklit etmek için */
export function registerMock(event: string, handler: MockHandler) {
  mocks[event] = handler;
}

export async function fetchNui<T = unknown>(event: string, data?: unknown): Promise<T> {
  if (isBrowser) {
    const handler = mocks[event];
    await new Promise((r) => setTimeout(r, 120));
    return (handler ? handler(data) : true) as T;
  }
  const resp = await fetch(`https://${resourceName}/${event}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(data ?? {}),
  });
  return resp.json() as Promise<T>;
}
