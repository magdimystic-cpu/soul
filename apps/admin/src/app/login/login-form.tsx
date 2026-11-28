'use client';

import { useActionState } from 'react';
import { loginAction, type LoginState } from '../actions';

interface Labels {
  email: string;
  password: string;
  submit: string;
  submitting: string;
  invalid: string;
  notConfigured: string;
  rateLimited: string;
}

const inputClass =
  'mt-2 w-full rounded-xl border border-soul-border bg-soul-bg2 px-4 py-3 text-sm text-soul-text placeholder:text-soul-muted transition focus:border-soul-gold/70 focus:outline-none';

export function LoginForm({ next, labels }: { next: string; labels: Labels }) {
  const [state, formAction, pending] = useActionState<LoginState, FormData>(loginAction, {
    error: null,
  });

  return (
    <form action={formAction} className="mt-6 space-y-4" noValidate>
      <input type="hidden" name="next" value={next} />
      <label className="block text-sm font-medium">
        {labels.email}
        <input
          name="email"
          type="email"
          autoComplete="username"
          required
          dir="ltr"
          defaultValue={state.email}
          key={state.email ?? ''}
          className={inputClass}
        />
      </label>
      <label className="block text-sm font-medium">
        {labels.password}
        <input
          name="password"
          type="password"
          autoComplete="current-password"
          required
          dir="ltr"
          className={inputClass}
        />
      </label>

      {state.error ? (
        <p
          role="alert"
          className="rounded-xl border border-soul-error/30 bg-soul-error/10 px-4 py-3 text-sm text-soul-error"
        >
          {labels[state.error]}
        </p>
      ) : null}

      <button
        type="submit"
        disabled={pending}
        className="soul-gradient w-full rounded-xl border border-soul-gold/40 px-4 py-3 font-semibold text-soul-text transition hover:border-soul-gold disabled:opacity-60"
      >
        {pending ? labels.submitting : labels.submit}
      </button>
    </form>
  );
}
