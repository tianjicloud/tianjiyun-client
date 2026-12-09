package winkey

const (
	ProviderKSP = "ksp"
	ProviderTPM = "tpm"
)

func validProvider(name string) bool {
	return name == ProviderKSP || name == ProviderTPM
}

// provisionProviders falls back from TPM to KSP, never the reverse.
func provisionProviders(requested string) []string {
	if requested == ProviderTPM {
		return []string{ProviderTPM, ProviderKSP}
	}
	return []string{ProviderKSP}
}

func openProviders() []string {
	return []string{ProviderTPM, ProviderKSP}
}

type providerOutcome struct {
	Provider       string
	FallbackReason string
}

// resolveOutcome adds a fallback reason only when a different provider answered.
func resolveOutcome(requested, succeeded string, fallbackErr error) providerOutcome {
	out := providerOutcome{Provider: succeeded}
	if succeeded != requested && fallbackErr != nil {
		out.FallbackReason = fallbackErr.Error()
	}
	return out
}

func (o providerOutcome) fields() map[string]any {
	fields := map[string]any{"provider": o.Provider}
	if o.FallbackReason != "" {
		fields["fallback_reason"] = o.FallbackReason
	}
	return fields
}
