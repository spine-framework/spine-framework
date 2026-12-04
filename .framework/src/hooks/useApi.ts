








import { useCallback, useEffect, useId, useRef, useState } from 'react'
import {
  keepPreviousData,
  useMutation as useReactMutation,
  useQuery,
  useQueryClient,
} from '@tanstack/react-query'

// useApi/usePaginatedApi/useMutation are thin stable wrappers over
// @tanstack/react-query. The query engine underneath provides request
// dedup, a shared cache, and stale-while-revalidate; these hooks keep the
// established call signatures so every existing call site — framework and
// custom apps — benefits without a migration.
//
// Staleness contract (decision 0041):
//  - Mount reads serve cached data instantly and revalidate in the
//    background when older than staleTime (default: QueryClient's, 30 s).
//  - execute() is an explicit refresh — it always hits the network
//    (staleTime: 0) so a Refresh button never returns cache.
//  - Any successful non-GET apiFetch call invalidates every cached query
//    (see lib/api.ts registerApiInvalidator) — writes can never leave a
//    mounted view serving stale records.
//  - Pass a `key` option to share one cache entry across hook instances;
//    without it each hook instance gets a private per-instance key.

interface UseApiOptions<T> {
  immediate?: boolean
  onSuccess?: (data: T) => void
  onError?: (error: string) => void
  initialData?: T
  deps?: any[]
  /** Stable cache key shared across hook instances (enables cross-component
   *  dedup). Without it, the hook gets a private per-instance key. */
  key?: readonly unknown[]
  /** Staleness window in ms — data younger than this mounts instantly
   *  without a network call. Default: the QueryClient's global staleTime. */
  staleTime?: number
}

interface UseApiReturn<T> {
  data: T | null
  loading: boolean
  error: string | null
  execute: (params?: any) => Promise<T>
  reset: () => void
  refetch: () => Promise<T>
}

export function useApi<T>(
  apiFunction: (params?: any) => Promise<T>,
  options: UseApiOptions<T> = {}
): UseApiReturn<T> {
  const { immediate = false, onSuccess, onError, initialData = null, key, staleTime } = options
  const queryClient = useQueryClient()
  const hookId = useId()

  const apiFunctionRef = useRef(apiFunction)
  const onSuccessRef = useRef(onSuccess)
  const onErrorRef = useRef(onError)
  apiFunctionRef.current = apiFunction
  onSuccessRef.current = onSuccess
  onErrorRef.current = onError

  const keyBase: readonly unknown[] = key ?? ['useApi', hookId]
  const [execParams, setExecParams] = useState<any>(undefined)

  const query = useQuery<T, Error>({
    queryKey: [...keyBase, execParams ?? null],
    queryFn: ({ signal }) => apiFunctionRef.current({ ...execParams, signal }),
    enabled: immediate,
    // Cast: react-query's NonFunctionGuard can't prove a generic T is not a
    // function type — the value is correct at runtime.
    placeholderData: (initialData === null ? undefined : () => initialData) as any,
    staleTime,
  })

  // Deduplicate onSuccess/onError firing between the execute() path and
  // observer-driven fetches (immediate, mount revalidate).
  const lastDataRef = useRef<T | undefined>(undefined)
  const lastErrorRef = useRef<Error | null>(null)

  const execute = useCallback(async (params?: any) => {
    setExecParams(params)
    try {
      const data = (await queryClient.fetchQuery<T>({
        queryKey: [...keyBase, params ?? null],
        queryFn: ({ signal }) => apiFunctionRef.current({ ...params, signal }),
        staleTime: 0,
      })) as T
      lastDataRef.current = data
      onSuccessRef.current?.(data)
      return data
    } catch (error: any) {
      lastErrorRef.current = error
      onErrorRef.current?.(error?.message || 'An error occurred')
      throw error
    }
  }, [queryClient, keyBase])

  const reset = useCallback(() => {
    setExecParams(undefined)
    queryClient.removeQueries({ queryKey: keyBase as unknown[], exact: false })
  }, [queryClient, keyBase])

  const refetch = useCallback(() => execute(), [execute])

  useEffect(() => {
    if (query.data !== undefined && query.data !== lastDataRef.current) {
      lastDataRef.current = query.data as T
      onSuccessRef.current?.(query.data as T)
    }
  }, [query.data])
  useEffect(() => {
    if (query.error && query.error !== lastErrorRef.current) {
      lastErrorRef.current = query.error
      onErrorRef.current?.(query.error.message)
    }
  }, [query.error])

  return {
    data: (query.data ?? null) as T | null,
    loading: query.isLoading,
    error: query.error?.message ?? null,
    execute,
    reset,
    refetch
  }
}

interface PaginatedApiState<T> {
  page: number
  totalPages: number
  totalItems: number
  itemsPerPage: number
}

interface UsePaginatedApiOptions<T> extends UseApiOptions<T[]> {
  itemsPerPage?: number
}

interface UsePaginatedApiReturn<T> extends UseApiReturn<T[]> {
  pagination: PaginatedApiState<T>
  setPage: (page: number) => void
  setItemsPerPage: (itemsPerPage: number) => void
  nextPage: () => void
  prevPage: () => void
  hasNextPage: boolean
  hasPrevPage: boolean
}

export function usePaginatedApi<T>(
  apiFunction: (params: { page: number; itemsPerPage: number; [key: string]: any }) => Promise<{
    data: T[]
    pagination: PaginatedApiState<T>
  }>,
  options: UsePaginatedApiOptions<T> = {}
): UsePaginatedApiReturn<T> {
  const {
    itemsPerPage: defaultItemsPerPage = 20,
    immediate = false,
    onSuccess,
    onError,
    key,
    staleTime,
  } = options
  const queryClient = useQueryClient()
  const hookId = useId()

  const apiFunctionRef = useRef(apiFunction)
  const onSuccessRef = useRef(onSuccess)
  const onErrorRef = useRef(onError)
  apiFunctionRef.current = apiFunction
  onSuccessRef.current = onSuccess
  onErrorRef.current = onError

  const keyBase: readonly unknown[] = key ?? ['usePaginatedApi', hookId]
  const [page, setPageState] = useState(1)
  const [perPage, setPerPage] = useState(defaultItemsPerPage)
  const [extraParams, setExtraParams] = useState<any>({})

  const makeKey = useCallback(
    (params: any, p: number, pp: number) => [...keyBase, params, p, pp],
    [keyBase]
  )

  const query = useQuery<{ data: T[]; pagination: PaginatedApiState<T> }, Error>({
    queryKey: makeKey(extraParams, page, perPage),
    queryFn: ({ signal }) =>
      apiFunctionRef.current({ page, itemsPerPage: perPage, ...extraParams, signal }),
    enabled: immediate,
    staleTime,
    placeholderData: keepPreviousData,
  })

  const pagination = query.data?.pagination ?? {
    page,
    totalPages: 0,
    totalItems: 0,
    itemsPerPage: perPage,
  }

  const execute = useCallback(async (params?: any) => {
    const merged = params ?? {}
    setExtraParams(merged)
    try {
      const result = await queryClient.fetchQuery({
        queryKey: makeKey(merged, page, perPage),
        queryFn: ({ signal }) =>
          apiFunctionRef.current({ page, itemsPerPage: perPage, ...merged, signal }),
        staleTime: 0,
      })
      onSuccessRef.current?.(result.data)
      return result.data
    } catch (error: any) {
      onErrorRef.current?.(error?.message || 'An error occurred')
      throw error
    }
  }, [queryClient, makeKey, page, perPage])

  const setPage = useCallback((p: number) => setPageState(p), [])

  const setItemsPerPage = useCallback((itemsPerPage: number) => {
    setPerPage(itemsPerPage)
    setPageState(1)
  }, [])

  const nextPage = useCallback(() => {
    if (page < pagination.totalPages) setPageState(page + 1)
  }, [page, pagination.totalPages])

  const prevPage = useCallback(() => {
    if (page > 1) setPageState(page - 1)
  }, [page])

  const reset = useCallback(() => {
    setPageState(1)
    setPerPage(defaultItemsPerPage)
    setExtraParams({})
    queryClient.removeQueries({ queryKey: keyBase as unknown[], exact: false })
  }, [defaultItemsPerPage, queryClient, keyBase])

  const refetch = useCallback(() => execute(extraParams), [execute, extraParams])

  const hasNextPage = page < pagination.totalPages
  const hasPrevPage = page > 1

  return {
    data: query.data?.data ?? null,
    loading: query.isLoading,
    error: query.error?.message ?? null,
    execute,
    reset,
    refetch,
    pagination,
    setPage,
    setItemsPerPage,
    nextPage,
    prevPage,
    hasNextPage,
    hasPrevPage
  }
}

interface MutationState<T> {
  data: T | null
  loading: boolean
  error: string | null
}

interface UseMutationOptions<T, P> {
  onSuccess?: (data: T) => void
  onError?: (error: string) => void
  onSettled?: () => void
  /** Query keys to invalidate on success. Default: invalidate everything
   *  (blunt but safe — apiFetch already invalidates all queries on any
   *  successful non-GET request). */
  invalidates?: readonly unknown[]
}

interface UseMutationReturn<T, P> {
  data: T | null
  loading: boolean
  error: string | null
  mutate: (params: P) => Promise<T>
  reset: () => void
}

export function useMutation<T, P = void>(
  mutationFunction: (params: P) => Promise<T>,
  options: UseMutationOptions<T, P> = {}
): UseMutationReturn<T, P> {
  const { onSuccess, onError, onSettled, invalidates } = options
  const queryClient = useQueryClient()

  const m = useReactMutation<T, Error, P>({
    mutationFn: (params: P) => mutationFunction(params),
    onSuccess: (data) => {
      // Covers mutations that bypass apiFetch; apiFetch-backed writes are
      // already invalidated by the registered api invalidator — the double
      // invalidate is idempotent.
      if (invalidates) {
        queryClient.invalidateQueries({ queryKey: invalidates as unknown[] })
      } else {
        queryClient.invalidateQueries()
      }
      onSuccess?.(data)
    },
    onError: (error) => onError?.(error?.message || 'An error occurred'),
    onSettled: () => onSettled?.(),
  })

  return {
    data: m.data ?? null,
    loading: m.isPending,
    error: m.error?.message ?? null,
    mutate: (params: P) => m.mutateAsync(params),
    reset: m.reset,
  }
}
