local orgs = import 'vendor/otterdog-defaults/otterdog-defaults.libsonnet';

local customRuleset(name) =
  orgs.newRepoRuleset(name) {
    include_refs+: [
      std.format('refs/heads/%s', name),
    ],
    required_pull_request+: {
      required_approving_review_count: 1,
      requires_last_push_approval: true,
      requires_review_thread_resolution: true,
      dismisses_stale_reviews: true,
    },
    requires_linear_history: true,
  };

local protectTags() = orgs.newRepoRuleset('tags-protection') {
  target: 'tag',
  include_refs: [
    '~ALL',
  ],
  allows_creations: true,
  allows_deletions: false,
  allows_updates: false,
  required_pull_request: null,
  required_status_checks: null,
};

orgs.newOrg('technology.csi', 'eclipse-csi') {
  settings+: {
    description: 'The Eclipse CSI project',
    discussion_source_repository: 'eclipse-csi/.github',
    has_discussions: true,
    name: 'Eclipse Common Security Infrastructure',
    web_commit_signoff_required: false,
  },
  secrets+: [
    orgs.newOrgSecret('GITLAB_API_TOKEN') {
      value: 'pass:bots/technology.csi/gitlab.eclipse.org/api-token',
    },
    orgs.newOrgSecret('GPG_KEY_ID') {
      value: 'pass:bots/technology.csi/gpg/key_id',
    },
    orgs.newOrgSecret('GPG_PASSPHRASE') {
      value: 'pass:bots/technology.csi/gpg/passphrase',
    },
    orgs.newOrgSecret('GPG_PRIVATE_KEY') {
      value: 'pass:bots/technology.csi/gpg/secret-subkeys.asc',
    },
    orgs.newOrgSecret('GPG_PUBLIC_KEY') {
      value: 'pass:bots/technology.csi/gpg/public-keys.asc',
    },
    orgs.newOrgSecret('CENTRAL_SONATYPE_TOKEN_PASSWORD') {
      value: 'pass:bots/technology.csi/central.sonatype.org/token-password',
    },
    orgs.newOrgSecret('CENTRAL_SONATYPE_TOKEN_USERNAME') {
      value: 'pass:bots/technology.csi/central.sonatype.org/token-username',
    },
    orgs.newOrgSecret('DOCKER_HUB_USERNAME') {
      value: 'pass:bots/technology.csi/docker.com/username',
    },
    orgs.newOrgSecret('DOCKER_HUB_TOKEN') {
      value: 'pass:bots/technology.csi/docker.com/api-token-hd7631',
    },
  ],
  _repositories+:: [
    orgs.newRepo('.github') {
      has_discussions: true,
    },
    orgs.newRepo('eclipse-csi.github.io') {
      allow_squash_merge: false,
      allow_update_branch: false,
      gh_pages_build_type: 'legacy',
      gh_pages_source_branch: 'main',
      gh_pages_source_path: '/',
      environments: [
        orgs.newEnvironment('github-pages') {
          branch_policies+: [
            'main',
          ],
          deployment_branch_policy: 'selected',
        },
      ],
    },
    orgs.newRepo('gradually') {
      description: 'This repository contains SDLC Security Levels for Eclipse Foundation Projects',
      archived: true,
    },
    orgs.newRepo('octopin') {
      archived: true,
      dependabot_security_updates_enabled: true,
      description: 'Analyses and pins GitHub actions in your workflows.',
      has_projects: false,
      topics+: [
        'github-actions',
        'python',
        'security',
        'supply-chain',
      ],
      webhooks: [
        orgs.newRepoWebhook('https://readthedocs.org/api/v2/webhook/octopin/285155/') {
          content_type: 'json',
          events+: [
            'create',
            'delete',
            'pull_request',
            'push',
          ],
          secret: 'pass:bots/technology.csi/readthedocs.org/octopin-webhook-secret',
        },
      ],
      environments: [
        orgs.newEnvironment('pypi'),
        orgs.newEnvironment('test-pypi'),
      ],
    },
    orgs.newRepo('pia') {
      code_scanning_default_setup_enabled: true,
      dependabot_security_updates_enabled: true,
      description: 'Project Identity Authority (PIA) authenticates Eclipse Foundation projects using OpenID Connect (OIDC).',
      has_discussions: true,
      private_vulnerability_reporting_enabled: true,
      topics+: [
        'python',
        'security',
        'supply-chain',
        'oidc',
      ],
      rulesets: [
        customRuleset('main') {
          bypass_actors+: [
            '@eclipse-csi/technology-csi-committers:pull_request',
          ],
        },
        protectTags(),
      ],
    },
    orgs.newRepo('otterdog') {
      code_scanning_default_setup_enabled: true,
      code_scanning_default_languages: [
        'actions',
        'python',
      ],
      dependabot_security_updates_enabled: true,
      description: 'OtterDog is a tool to manage GitHub organizations at scale using a configuration as code approach. It is actively used by the Eclipse Foundation to manage its numerous projects hosted on GitHub.',
      gh_pages_build_type: 'workflow',
      has_discussions: true,
      has_projects: true,
      homepage: 'https://csi.eclipse.dev/otterdog/',
      private_vulnerability_reporting_enabled: true,
      topics+: [
        'asyncio',
        'configuration-as-code',
        'github-config',
        'python',
        'security',
        'supply-chain',
      ],
      webhooks: [
        orgs.newRepoWebhook('https://readthedocs.org/api/v2/webhook/otterdog/260699/') {
          content_type: 'json',
          events+: [
            'create',
            'delete',
            'pull_request',
            'push',
          ],
          secret: 'pass:bots/technology.csi/readthedocs.org/otterdog-webhook-secret',
        },
      ],
      environments: [
        orgs.newEnvironment('github-pages') {
          branch_policies+: [
            'main',
          ],
          deployment_branch_policy: 'selected',
        },
        orgs.newEnvironment('pull-request-preview'),
        orgs.newEnvironment('pypi'),
        orgs.newEnvironment('test-pypi'),
      ],
      secrets+: [
        orgs.newRepoSecret('GH_PREVIEW_TOKEN') {
          value: 'pass:bots/technology.csi/github.com/otterdog-website-preview-token',
        },
      ],
      rulesets: [
        customRuleset('main') {
          bypass_actors+: [
            '@eclipse-csi/technology-csi-committers:pull_request',
          ],
          required_status_checks+: {
            status_checks+: [
              'test (3.14)',
              'analyze',
            ],
          },
          copilot_code_review: orgs.newCopilotCodeReview() {
            review_draft_pull_requests: true,
            review_on_push: true,
          },
        },
        protectTags(),
      ],
      actions_policies: [
        orgs.newRepoActionsPolicy('docs-preview') {
          include_workflows: [
            '.github/workflows/docs-preview.yml',
          ],
          allowed_events: [
            'pull_request_target',
          ],
        },
      ],
    },
    orgs.newRepo('otterdog-website-preview') {
      description: 'Previews of the documentation of the pull requests of eclipse-csi/otterdog',
      gh_pages_build_type: 'legacy',
      gh_pages_source_branch: 'gh-pages-preview',
      gh_pages_source_path: '/',
      homepage: 'https://csi.eclipse.dev/otterdog-website-preview/',
      environments: [
        orgs.newEnvironment('github-pages') {
          branch_policies+: [
            'gh-pages-preview',
          ],
          deployment_branch_policy: 'selected',
        },
      ],
    },
    orgs.newRepo('rsrr') {
      code_scanning_default_setup_enabled: true,
      dependabot_security_updates_enabled: true,
      description: 'Rapid Security Review Runner. A CLI to run automated checks for Eclipse Foundation Rapid Security Reviews.',
      has_discussions: true,
      private_vulnerability_reporting_enabled: true,
      topics+: [
        'python',
        'security',
      ],
      rulesets: [
        customRuleset('main'),
      ],
    },
    orgs.newRepo('security-handbook') {
      description: 'This repository contains the source for the Eclipse Foundation Security Handbook.',
      gh_pages_build_type: 'workflow',
      homepage: 'https://csi.eclipse.dev/security-handbook/',
      branch_protection_rules: [
        orgs.newBranchProtectionRule('main') {
          required_approving_review_count: 0,
        },
      ],
      environments: [
        orgs.newEnvironment('github-pages') {
          branch_policies+: [
            'main',
          ],
          deployment_branch_policy: 'selected',
        },
      ],
      rulesets: [
        orgs.newRepoRuleset('main') {
          include_refs+: [
            'refs/heads/main',
          ],
          required_pull_request: null,
          required_status_checks: null,
        },
      ],
    },
    orgs.newRepo('dependency-track') {
      description: 'Configuration files and guides for deployment and usage of Dependency Track at the Eclipse Foundation',
      homepage: 'https://sbom.eclipse.org',
    },
    orgs.newRepo('sonatype-lifecycle') {
      description: 'Configuration files and guides for deployment and usage of Sonatype Lifecycle at the Eclipse Foundation',
      archived: true,
    },
    orgs.newRepo('workflows') {
      dependabot_security_updates_enabled: true,
      description: 'Collection of reusable workflows.',
      has_projects: false,
      has_wiki: false,
    },
    orgs.newRepo('helm-charts') {
      description: 'This repository contains the helm-charts source from Eclipse Foundation Security Infrastructure projects.',
      gh_pages_build_type: 'legacy',
      gh_pages_source_branch: 'gh-pages',
      gh_pages_source_path: '/',
      homepage: 'https://csi.eclipse.dev/helm-charts/',
      environments: [
        orgs.newEnvironment('github-pages') {
          branch_policies+: [
            'gh-pages',
          ],
          deployment_branch_policy: 'selected',
        },
      ],
      secrets+: [
        orgs.newRepoSecret('DEPENDABOT_HELM_BUMP_TOKEN') {
          value: 'pass:bots/technology.cbi/github.com/dependabot-helm-bump-token',
        },
      ],
      rulesets: [
        customRuleset('main') {
          bypass_actors+: [
            '@eclipse-csi/technology-csi-committers:pull_request',
          ],
        },
        protectTags(),
      ],
    },
    orgs.newRepo('codesign-tools') {
      description: 'Tools for signing artifacts via the SignPath REST API',
      homepage: 'https://csi.eclipse.dev/codesign-tools/',
      gh_pages_build_type: 'workflow',
      environments: [
        orgs.newEnvironment('github-pages') {
          branch_policies+: [
            'main',
            'tag:v*',
          ],
          deployment_branch_policy: 'selected',
        },
        orgs.newEnvironment('release'),
      ],
      rulesets: [
        orgs.newRepoRuleset('default_branch') {
          include_refs+: [
            '~DEFAULT_BRANCH',
          ],
          required_pull_request: null,
          required_status_checks+: {
            status_checks: [],
          },
        },
        protectTags(),
      ],
      workflows+: {
        sha_pinning_required: true,
      },
    },
    orgs.newRepo('skills') {
      description: 'Eclipse CSI Agentic AI Skills',
      topics+: [
        'agent-skills',
      ],
    },
    orgs.newRepo('advisoryhub') {
      description: 'Eclipse CSI AdvisoryHub Application',
      gh_pages_build_type: 'workflow',
      homepage: 'https://csi.eclipse.dev/advisoryhub/dev/',
      private_vulnerability_reporting_enabled: true,
      environments: [
        orgs.newEnvironment('github-pages') {
          branch_policies+: [
            'main',
          ],
          deployment_branch_policy: 'selected',
        },
      ],
      topics+: [
        'advisory',
        'vdp',
      ],
      rulesets: [
        customRuleset('main') {
          bypass_actors+: [
            '@eclipse-csi/technology-csi-committers:pull_request',
          ],
          required_status_checks+: {
            status_checks+: [
              'Tests',
              'Django checks',
              'Type check (mypy + django-stubs)',
              'Helm chart (lint + render + kubeconform)',
              'Dependency audit (pip-audit)',
              'zizmor (workflow audit)',
            ],
          },
          copilot_code_review: orgs.newCopilotCodeReview() {
            review_draft_pull_requests: true,
            review_on_push: true,
          },
        },
        protectTags(),
      ],
    },
    orgs.newRepo('sealform') {
      description: 'Eclipse CSI Sealform: manage a SignPath organization as code.',
      topics+: [
        'signpath',
        'codesigning',
      ],
    },
    orgs.newRepo('codesign-action') {
      description: 'Eclipse CSI Codesign Action: a GitHub action to easily sign binaries with SignPath',
      topics+: [
        'signpath',
        'codesigning',
        'github-action',
      ],
      workflows+: {
        sha_pinning_required: true,
      },
    },
  ],
}
