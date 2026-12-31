package v1alpha1

import (
	"strings"
	"struct"
	"time"
)

#ClusterPushSecret: {
	_embeddedResource

	// APIVersion defines the versioned schema of this representation of an object.
	// Servers should convert recognized schemas to the latest internal value, and
	// may reject unrecognized values.
	// More info:
	// https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources
	apiVersion?: string

	// Kind is a string value representing the REST resource this object represents.
	// Servers may infer this from the endpoint the client submits requests to.
	// Cannot be updated.
	// In CamelCase.
	// More info:
	// https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds
	kind?:     string
	metadata?: {}

	// ClusterPushSecretSpec defines the configuration for a ClusterPushSecret resource.
	spec?: {
		// A list of labels to select by to find the Namespaces to create the
		// ExternalSecrets in. The selectors are ORed.
		namespaceSelectors?: [...{
			// matchExpressions is a list of label selector requirements. The requirements are ANDed.
			matchExpressions?: [...{
				// key is the label key that the selector applies to.
				key!: string

				// operator represents a key's relationship to a set of values.
				// Valid operators are In, NotIn, Exists and DoesNotExist.
				operator!: string

				// values is an array of string values. If the operator is In or NotIn,
				// the values array must be non-empty. If the operator is Exists or DoesNotExist,
				// the values array must be empty. This array is replaced during a strategic
				// merge patch.
				values?: [...string]
			}]

			// matchLabels is a map of {key,value} pairs. A single {key,value} in the matchLabels
			// map is equivalent to an element of matchExpressions, whose key field is "key", the
			// operator is "In", and the values array contains only "value". The requirements are ANDed.
			matchLabels?: [string]: string
		}]

		// The metadata of the external secrets to be created
		pushSecretMetadata?: {
			annotations?: [string]: string
			labels?: [string]:      string
		}

		// The name of the push secrets to be created.
		// Defaults to the name of the ClusterPushSecret
		pushSecretName?: strings.MaxRunes(
			253,
		) &
			strings.MinRunes(
				1,
			) &
			=~"^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$"

		// PushSecretSpec defines what to do with the secrets.
		pushSecretSpec!: {
			// Secret Data that should be pushed to providers
			data?: [...{
				// Used to define a conversion Strategy for the secret keys
				conversionStrategy?: "None" | "ReverseUnicode"

				// Match a given Secret Key to be pushed to the provider.
				match!: {
					// Remote Refs to push to providers.
					remoteRef!: {
						// Name of the property in the resulting secret
						property?: string

						// Name of the resulting provider secret.
						remoteKey!: string
					}

					// Secret Key to be pushed
					secretKey?: string
				}

				// Metadata is metadata attached to the secret.
				// The structure of metadata is provider specific, please look it up in the provider documentation.
				metadata?: null | bool | number | string | [...] | {...}
			}]

			// DataTo defines bulk push rules that expand source Secret keys into provider entries.
			dataTo?: [...{
				// Used to define a conversion Strategy for the secret keys
				conversionStrategy?: "None" | "ReverseUnicode"

				// Match pattern for selecting keys from the source Secret.
				// If not specified, all keys are selected.
				match?: {
					// Regexp matches keys by regular expression.
					// If not specified, all keys are matched.
					regexp?: string
				}

				// Metadata is metadata attached to the secret.
				// The structure of metadata is provider specific, please look it up in the provider documentation.
				metadata?: null | bool | number | string | [...] | {...}

				// RemoteKey is the name of the single provider secret that will receive ALL
				// matched keys bundled as a JSON object (e.g. {"DB_HOST":"...","DB_USER":"..."}).
				// When set, per-key expansion is skipped and a single push is performed.
				// The provider's store prefix (if any) is still prepended to this value.
				// When not set, each matched key is pushed as its own individual provider secret.
				remoteKey?: string

				// Rewrite operations to transform keys before pushing to the provider.
				// Operations are applied sequentially.
				rewrite?: [...{
					// Used to rewrite with regular expressions.
					regexp?: {
						// Used to define the regular expression of a re.Compiler.
						source!: string

						// Used to define the target pattern of a ReplaceAll operation.
						target!: string
					}

					// Used to apply string transformation on the secrets.
					transform?: {
						// Used to define the template to apply on the secret name.
						// `.value ` will specify the secret name in the template.
						template!: string
					}
				}]

				// StoreRef specifies which SecretStore to push to. Required.
				storeRef?: {
					// Kind of the SecretStore resource (SecretStore or ClusterSecretStore)
					kind?: "SecretStore" | "ClusterSecretStore"

					// Optionally, sync to secret stores with label selector
					labelSelector?: {
						// matchExpressions is a list of label selector requirements. The requirements are ANDed.
						matchExpressions?: [...{
							// key is the label key that the selector applies to.
							key!: string

							// operator represents a key's relationship to a set of values.
							// Valid operators are In, NotIn, Exists and DoesNotExist.
							operator!: string

							// values is an array of string values. If the operator is In or NotIn,
							// the values array must be non-empty. If the operator is Exists or DoesNotExist,
							// the values array must be empty. This array is replaced during a strategic
							// merge patch.
							values?: [...string]
						}]

						// matchLabels is a map of {key,value} pairs. A single {key,value} in the matchLabels
						// map is equivalent to an element of matchExpressions, whose key field is "key", the
						// operator is "In", and the values array contains only "value". The requirements are ANDed.
						matchLabels?: [string]: string
					}

					// Optionally, sync to the SecretStore of the given name
					name?: strings.MaxRunes(
						253,
					) &
						strings.MinRunes(
							1,
						) &
						=~"^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$"
				}
			}]

			// Deletion Policy to handle Secrets in the provider.
			deletionPolicy?: "Delete" | "None"

			// The Interval to which External Secrets will try to push a secret definition
			refreshInterval?: string
			secretStoreRefs!: [...{
				// Kind of the SecretStore resource (SecretStore or ClusterSecretStore)
				kind?: "SecretStore" | "ClusterSecretStore"

				// Optionally, sync to secret stores with label selector
				labelSelector?: {
					// matchExpressions is a list of label selector requirements. The requirements are ANDed.
					matchExpressions?: [...{
						// key is the label key that the selector applies to.
						key!: string

						// operator represents a key's relationship to a set of values.
						// Valid operators are In, NotIn, Exists and DoesNotExist.
						operator!: string

						// values is an array of string values. If the operator is In or NotIn,
						// the values array must be non-empty. If the operator is Exists or DoesNotExist,
						// the values array must be empty. This array is replaced during a strategic
						// merge patch.
						values?: [...string]
					}]

					// matchLabels is a map of {key,value} pairs. A single {key,value} in the matchLabels
					// map is equivalent to an element of matchExpressions, whose key field is "key", the
					// operator is "In", and the values array contains only "value". The requirements are ANDed.
					matchLabels?: [string]: string
				}

				// Optionally, sync to the SecretStore of the given name
				name?: strings.MaxRunes(
					253,
				) &
					strings.MinRunes(
						1,
					) &
					=~"^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$"
			}]

			// The Secret Selector (k8s source) for the Push Secret
			selector!: struct.MaxFields(
				1,
			) & struct.MinFields(
				1,
			) & {
				// Point to a generator to create a Secret.
				generatorRef?: {
					// Specify the apiVersion of the generator resource
					apiVersion?: string

					// Specify the Kind of the generator resource
					kind!: "ACRAccessToken" |
						"BeyondtrustWorkloadCredentialsDynamicSecret" |
						"ClusterGenerator" |
						"CloudsmithAccessToken" |
						"ECRAuthorizationToken" |
						"Fake" |
						"GCRAccessToken" |
						"GithubAccessToken" |
						"GitlabDeployToken" |
						"QuayAccessToken" |
						"Password" |
						"SSHKey" |
						"STSSessionToken" |
						"UUID" |
						"VaultDynamicSecret" |
						"Webhook" |
						"Grafana" |
						"MFA"

					// Specify the name of the generator resource
					name!: strings.MaxRunes(
						253,
					) &
						strings.MinRunes(
							1,
						) &
						=~"^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$"
				}

				// Select a Secret to Push.
				secret?: {
					// Name of the Secret.
					// The Secret must exist in the same namespace as the PushSecret manifest.
					name?: strings.MaxRunes(
						253,
					) &
						strings.MinRunes(
							1,
						) &
						=~"^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$"

					// Selector chooses secrets using a labelSelector.
					selector?: {
						// matchExpressions is a list of label selector requirements. The requirements are ANDed.
						matchExpressions?: [...{
							// key is the label key that the selector applies to.
							key!: string

							// operator represents a key's relationship to a set of values.
							// Valid operators are In, NotIn, Exists and DoesNotExist.
							operator!: string

							// values is an array of string values. If the operator is In or NotIn,
							// the values array must be non-empty. If the operator is Exists or DoesNotExist,
							// the values array must be empty. This array is replaced during a strategic
							// merge patch.
							values?: [...string]
						}]

						// matchLabels is a map of {key,value} pairs. A single {key,value} in the matchLabels
						// map is equivalent to an element of matchExpressions, whose key field is "key", the
						// operator is "In", and the values array contains only "value". The requirements are ANDed.
						matchLabels?: [string]: string
					}
				}
			}

			// Template defines a blueprint for the created Secret resource.
			template?: {
				data?: [string]: string

				// EngineVersion specifies the template engine version
				// that should be used to compile/execute the
				// template specified in .data and .templateFrom[].
				engineVersion?: "v2"

				// TemplateMergePolicy defines how the rendered template should be merged with
				// the existing Secret data.
				mergePolicy?: "Replace" | "Merge"

				// ExternalSecretTemplateMetadata defines metadata fields for the Secret blueprint.
				metadata?: {
					annotations?: [string]: string
					finalizers?: [...string]
					labels?: [string]: string
				}
				templateFrom?: [...{
					// TemplateRef specifies a reference to either a ConfigMap or a Secret resource.
					configMap?: {
						// A list of keys in the ConfigMap/Secret to use as templates for Secret data
						items!: [...{
							// A key in the ConfigMap/Secret
							key!: strings.MaxRunes(
								253,
							) &
								strings.MinRunes(
									1,
								) &
								=~"^[-._a-zA-Z0-9]+$"

							// TemplateScope specifies how the template keys should be interpreted.
							templateAs?: "Values" | "KeysAndValues"
						}]

						// The name of the ConfigMap/Secret resource
						name!: strings.MaxRunes(
							253,
						) &
							strings.MinRunes(
								1,
							) &
							=~"^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$"
					}
					literal?: string

					// TemplateRef specifies a reference to either a ConfigMap or a Secret resource.
					secret?: {
						// A list of keys in the ConfigMap/Secret to use as templates for Secret data
						items!: [...{
							// A key in the ConfigMap/Secret
							key!: strings.MaxRunes(
								253,
							) &
								strings.MinRunes(
									1,
								) &
								=~"^[-._a-zA-Z0-9]+$"

							// TemplateScope specifies how the template keys should be interpreted.
							templateAs?: "Values" | "KeysAndValues"
						}]

						// The name of the ConfigMap/Secret resource
						name!: strings.MaxRunes(
							253,
						) &
							strings.MinRunes(
								1,
							) &
							=~"^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$"
					}

					// Target specifies where to place the template result.
					// For Secret resources the accepted values are empty, "Data", "Annotations" and "Labels";
					// any other value is rejected because it would allow writes to privileged Secret fields.
					// For custom resources (when spec.target.manifest is set), this supports
					// nested paths like "spec.database.config" or "data".
					target?: string

					// Used to define a decoding Strategy for the rendered template values.
					// Defaults to None when omitted.
					valuesDecodingStrategy?: "Auto" | "Base64" | "Base64URL" | "None"
				}]
				type?: string
			}

			// UpdatePolicy to handle Secrets in the provider.
			updatePolicy?: "Replace" | "IfNotExists"
		}

		// The time in which the controller should reconcile its objects and recheck namespaces for labels.
		refreshTime?: string
	}

	// ClusterPushSecretStatus contains the status information for the ClusterPushSecret resource.
	status?: {
		conditions?: [...{
			lastTransitionTime?: time.Time
			message?:            string
			reason?:             string
			status!:             string

			// PushSecretConditionType indicates the condition of the PushSecret.
			type!: string
		}]

		// Failed namespaces are the namespaces that failed to apply an PushSecret
		failedNamespaces?: [...{
			// Namespace is the namespace that failed when trying to apply an PushSecret
			namespace!: string

			// Reason is why the PushSecret failed to apply to the namespace
			reason?: string
		}]

		// ProvisionedNamespaces are the namespaces where the ClusterPushSecret has secrets
		provisionedNamespaces?: [...string]
		pushSecretName?:        string
	}

	_embeddedResource: {
		apiVersion!: string
		kind!:       string
		metadata?:   {...}
	}
	apiVersion: "external-secrets.io/v1alpha1"
	kind:       "ClusterPushSecret"
	metadata!: {
		name!:      string
		namespace?: string
		labels?: [string]:      string
		annotations?: [string]: string
		...
	}
}
