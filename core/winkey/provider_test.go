package winkey

import (
	"errors"
	"testing"
)

func TestValidProvider(t *testing.T) {
	for _, name := range []string{ProviderKSP, ProviderTPM} {
		if !validProvider(name) {
			t.Errorf("validProvider(%q) = false, want true", name)
		}
	}
	for _, name := range []string{"", "TPM", "software", "pcp"} {
		if validProvider(name) {
			t.Errorf("validProvider(%q) = true, want false", name)
		}
	}
}

func TestProvisionProvidersOrder(t *testing.T) {
	if got := provisionProviders(ProviderTPM); len(got) != 2 || got[0] != ProviderTPM || got[1] != ProviderKSP {
		t.Errorf("provisionProviders(tpm) = %v, want [tpm ksp]", got)
	}
	if got := provisionProviders(ProviderKSP); len(got) != 1 || got[0] != ProviderKSP {
		t.Errorf("provisionProviders(ksp) = %v, want [ksp]", got)
	}
	// An unknown request must never reach the TPM implicitly.
	if got := provisionProviders(""); len(got) != 1 || got[0] != ProviderKSP {
		t.Errorf("provisionProviders(empty) = %v, want [ksp]", got)
	}
}

func TestOpenProvidersTriesTPMFirst(t *testing.T) {
	got := openProviders()
	if len(got) != 2 || got[0] != ProviderTPM || got[1] != ProviderKSP {
		t.Fatalf("openProviders() = %v, want [tpm ksp]", got)
	}
}

func TestResolveOutcome(t *testing.T) {
	t.Run("tpm success", func(t *testing.T) {
		out := resolveOutcome(ProviderTPM, ProviderTPM, nil)
		if out.Provider != ProviderTPM || out.FallbackReason != "" {
			t.Fatalf("outcome = %+v, want tpm without fallback", out)
		}
		fields := out.fields()
		if fields["provider"] != ProviderTPM {
			t.Errorf("provider field = %v, want tpm", fields["provider"])
		}
		if _, ok := fields["fallback_reason"]; ok {
			t.Errorf("unexpected fallback_reason in %v", fields)
		}
	})

	t.Run("ksp success", func(t *testing.T) {
		out := resolveOutcome(ProviderKSP, ProviderKSP, nil)
		if out.Provider != ProviderKSP || out.FallbackReason != "" {
			t.Fatalf("outcome = %+v, want ksp without fallback", out)
		}
	})

	t.Run("tpm falls back to ksp", func(t *testing.T) {
		err := errors.New("NTE_DEVICE_NOT_READY")
		out := resolveOutcome(ProviderTPM, ProviderKSP, err)
		if out.Provider != ProviderKSP {
			t.Fatalf("provider = %q, want ksp", out.Provider)
		}
		if out.FallbackReason != err.Error() {
			t.Fatalf("fallback_reason = %q, want %q", out.FallbackReason, err.Error())
		}
		fields := out.fields()
		if fields["provider"] != ProviderKSP {
			t.Errorf("provider field = %v, want ksp", fields["provider"])
		}
		if fields["fallback_reason"] != err.Error() {
			t.Errorf("fallback_reason field = %v, want %q", fields["fallback_reason"], err.Error())
		}
	})

	t.Run("fallback without a reason is not reported", func(t *testing.T) {
		out := resolveOutcome(ProviderTPM, ProviderKSP, nil)
		if out.FallbackReason != "" {
			t.Errorf("fallback_reason = %q, want empty", out.FallbackReason)
		}
		if _, ok := out.fields()["fallback_reason"]; ok {
			t.Error("unexpected fallback_reason field")
		}
	})
}
