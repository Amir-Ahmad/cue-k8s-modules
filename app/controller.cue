package app

import (
	"list"
	"github.com/amir-ahmad/cue-k8s-modules/app/k8s"
)

#DeploymentController:  "Deployment"
#StatefulSetController: "StatefulSet"
#DaemonSetController:   "DaemonSet"
#CronJobController:     "CronJob"
#JobController:         "Job"
#ControllerType:        #DeploymentController | #StatefulSetController | #DaemonSetController | #CronJobController | #JobController

#PDBConfig: k8s.#PodDisruptionBudgetSpec & {
	selector?: _|_
	let availability = (int & >=0) | =~"^(100|[0-9]{1,2})%$"
	({minAvailable!: availability, maxUnavailable?: _|_} |
		{maxUnavailable!: availability, minAvailable?: _|_})
}

#ControllerConfig: {
	type!:    #ControllerType
	metadata: k8s.#Metadata
	pod:      #PodConfig

	// set spec of controller directly
	spec: {...}

	// A minimal service is automatically created when there is 1+ exposed port.
	// service.spec or service.metadata can be specified here for additional customisation.
	service: #ServiceConfig

	// Create a PodDisruptionBudget with the controller's selector.
	// Set exactly one of minAvailable or maxUnavailable, e.g. pdb: maxUnavailable: "25%".
	pdb?: #PDBConfig

	// volume, container and initContainer are a port of #PodConfig but for ease of use,
	// they can be specified directly in the controller.
	container:     #PodConfig.container
	initContainer: #PodConfig.initContainer
	volume:        #PodConfig.volume

	// selectorLabels are used to uniquely identify the workload.
	selectorLabels: [string]: string

	// Any additional fields or properties can be set under `x:`
	// This allows for additional abstractions and logic that is specific to your use case.
	x: {...}
}

#Deployment: {
	c=#config: #ControllerConfig

	out: k8s.#Deployment & {
		metadata: c.metadata

		spec: {
			selector: matchLabels: c.selectorLabels
		} & c.spec

		spec: template: (#PodTemplate & {
			#config: c.pod & {
				volume:        c.volume
				container:     c.container
				initContainer: c.initContainer
			}
		}).out
	}
}

#DaemonSet: {
	c=#config: #ControllerConfig

	out: k8s.#DaemonSet & {
		metadata: c.metadata

		spec: {
			selector: matchLabels: c.selectorLabels
		} & c.spec

		spec: template: (#PodTemplate & {
			#config: c.pod & {
				volume:        c.volume
				container:     c.container
				initContainer: c.initContainer
			}
		}).out
	}
}

#StatefulSet: {
	c=#config: #ControllerConfig

	out: k8s.#StatefulSet & {
		metadata: c.metadata

		spec: {
			selector: matchLabels: c.selectorLabels
			serviceName: c.metadata.name
		} & c.spec

		spec: template: (#PodTemplate & {
			#config: c.pod & {
				volume:        c.volume
				container:     c.container
				initContainer: c.initContainer
			}
		}).out
	}
}

#CronJob: {
	c=#config: #ControllerConfig

	out: k8s.#CronJob & {
		metadata: c.metadata
		spec:     c.spec

		spec: jobTemplate: spec: template: (#PodTemplate & {
			#config: c.pod & {
				volume:        c.volume
				container:     c.container
				initContainer: c.initContainer
			}
		}).out
	}
}

#Job: {
	c=#config: #ControllerConfig

	out: k8s.#Job & {
		metadata: c.metadata
		spec:     c.spec

		spec: template: (#PodTemplate & {
			#config: c.pod & {
				volume:        c.volume
				container:     c.container
				initContainer: c.initContainer
			}
		}).out
	}
}

#Controller: {
	c=#config: #ControllerConfig

	let clusterIpPorts = [
		for container in c.container
		for p in container.port
		if p.expose == true if p.type == "ClusterIP" {p},
	]
	let nodePorts = [
		for container in c.container
		for p in container.port
		if p.expose == true if p.type == "NodePort" {p},
	]
	let combinedPorts = list.Concat([clusterIpPorts, nodePorts])

	out: [
		if c.type == #DeploymentController {
			(#Deployment & {#config: c}).out
		},
		if c.type == #DaemonSetController {
			(#DaemonSet & {#config: c}).out
		},
		if c.type == #StatefulSetController {
			(#StatefulSet & {#config: c}).out
		},
		if c.type == #CronJobController {
			(#CronJob & {#config: c}).out
		},
		if c.type == #JobController {
			(#Job & {#config: c}).out
		},
		if c.pdb != _|_ {
			k8s.#PodDisruptionBudget & {
				metadata: {
					name:      c.metadata.name
					namespace: c.metadata.namespace
					labels:    c.metadata.labels
				}
				spec: {
					selector: matchLabels: c.selectorLabels
					for k, v in c.pdb {(k): v}
				}
			}
		},
		if len(combinedPorts) > 0 {
			(#Service & {
				#config: {
					ports:          combinedPorts
					selectorLabels: c.selectorLabels
					spec: type: string | *"ClusterIP"
					if len(nodePorts) > 0 {
						spec: type: "NodePort"
					}
				} & c.service
			}).out
		},
	]
}
